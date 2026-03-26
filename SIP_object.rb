module TLH_Structures_LLC
    module SIP_structures
        # SIP_object base class
        class SIP_object
            attr_reader :type,:layer,:family,:definition,:parent
            attr_accessor :object
            # Shared across all wall-type subclasses; overridden per class where needed.
            attr_accessor :exterior_layer, :interior_layer
            #------------------------------------------------------
            def initialize(**opts)
                puts("Opts in Object: #{opts}") if DEBUG
                @type = opts[:type] #|| default_type
                @layer = opts[:layer] || default_layer
                @definition = opts[:definition]
                @object = opts[:object]
                @parent = opts[:parent] || default_parent
                @family = opts[:family] || default_family
                post_initialize(opts)

                #purge unused definitions to increase speed and improve naming
                definitions = Sketchup.active_model.definitions
                definitions.purge_unused

                if @object.nil?
                    object = @family.add_group
                    @object = object.to_component
                    @object.definition.name = definition
                    @object.layer = SIP_tools.add_layer(layer)
                    @object.name = type
                    @object.set_attribute SIP_DICTIONARY, TYPE, type
                    @object.set_attribute SIP_DICTIONARY, DEFINITION, definition
                    
                    puts("Added: #{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}:type:#{@object.get_attribute(SIP_DICTIONARY,TYPE)}") if DEBUG
                    puts("***********************************************") if DEBUG
                else
                    puts("Creating from: #{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}:type:#{@object.get_attribute(SIP_DICTIONARY,TYPE)}") if DEBUG
                    puts("Instance name: #{@object.name}") if DEBUG
                    puts("Definition name: #{@object.definition.name}") if DEBUG
                    puts("***********************************************") if DEBUG
                end # if
            end # initialize
            #------------------------------------------------------
            def copy(sip_object)
                copied_object = sip_object.object.copy
                status = copied_object.make_unique
                new = SIP_panel.new(family: entities_in_object, 
                    type:sip_object.type,
                    layer:sip_object.layer,
                    definition:sip_object.definition,
                    object:copied_object)
                    new.object.name = sip_object.type
                
                return new
            end # copy          
            #------------------------------------------------------
            # Base post_initialize for wall-type objects.
            # Sets exterior/interior layer, definition, and type from opts with defaults.
            # Gable subclasses call super(opts) then add rake/pitch.
            def post_initialize(opts)
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
            end # post_initialize
            #------------------------------------------------------
            def default_exterior_layer
                "1 - Walls - Exterior"
            end # default_exterior_layer
            #------------------------------------------------------
            def default_interior_layer
                "1 - Walls - Interior"
            end # default_interior_layer
            #------------------------------------------------------
            def default_parent

                if @object.nil?
                    @parent = Sketchup.active_model
                elsif @object.parent.is_a?(Sketchup::ComponentDefinition)
                    model = Sketchup.active_model
                    entities = model.entities
                    entities = entities.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                    entities = entities.select {|entity| entity.definition.name == @object.parent.name}
                    @parent = entities.first
                    puts("Default Parent Name: #{@parent.definition.name}") if DEBUG
                end # if
                return @parent
            end # default_parent
            #------------------------------------------------------
            def default_family
                    model = Sketchup.active_model
                    @family = model.active_entities
            end # default_family
            #------------------------------------------------------
            def default_type
                "Object"
            end # default_type
            #------------------------------------------------------
            def definition
                @definition
            end # definition
            #------------------------------------------------------
            def default_layer
                "Layer0"
            end # default_type
            #------------------------------------------------------
            def display_dictionaries
                if @object.attribute_dictionaries.count == 0
                    puts("There are no dictionaries attached to this object") if DEBUG
                    return nil
                else
                    puts("Attribute Dictionary Names:") if DEBUG
                    @object.attribute_dictionaries.each {|dictionary| puts(dictionary.name) if DEBUG
                        dictionary.each { | key, value |
                            puts("#{key} = #{value}") if DEBUG
                            }
                    }
                end # if
            end # display_dictionaries
            #------------------------------------------------------
            # Returns an array of Point3Ds on the top of the object
            def top
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by Z values
                points.sort_by! {|point| point.z}

                # select Point3Ds with Z values equal to highest Z value
                max_z_pt = points.last
                return_value = points.select {|point| point.z == max_z_pt.z}

                # sort left to right
                return_value.sort_by! {|point| point.x}
                puts("Top: #{return_value}") if DEBUG
                return return_value
            end # top
            #------------------------------------------------------
            # Returns an array of Point3Ds on the top of the object
            def top_interior_face
                # get Point3Ds on the interior face
                points = back_corners_ordered

                # sort by Z values
                points.sort_by! {|point| point.z}

                # select Point3Ds with Z values equal to highest Z value
                max_z_pt = points.last
                return_value = points.select {|point| point.z == max_z_pt.z}

                # sort left to right
                return_value.sort_by! {|point| point.x}

                return return_value
            end # top
            #------------------------------------------------------
            # Returns an array of Point3Ds on the bottom of the object
            def bottom

                # get Point3Ds on the front face
                points = front_corners_ordered
                # sort by Z values
                points.sort_by! {|point| point.z}

                # select Point3Ds with Z values equal to lowest Z value
                min_z_pt = points.first
                return_value = points.select {|point| point.z == min_z_pt.z}

                # sort left to right
                return_value.sort_by! {|point| point.x}

                return return_value
            end # bottom
            #------------------------------------------------------
            # Returns an array of Point3Ds on the right of the object
            def right
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by X values
                points.sort_by! {|point| point.x}

                # select Point3Ds with X values equal to max X value
                max_x_pt = points.last
                return_value = points.select {|point| point.x == max_x_pt.x}

                # sort bottom to top
                return_value.sort_by! {|point| point.z}

                return return_value
            end # right
            #------------------------------------------------------
            # Returns an array of Point3Ds on the left of the object
            def left
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by X values
                points.sort_by! {|point| point.x}

                # select Point3Ds with X values equal to max X value
                min_x_pt = points.first
                return_value = points.select {|point| point.x == min_x_pt.x}

                # sort bottom to top
                return_value.sort_by! {|point| point.z}

                return return_value
            end # left
            #------------------------------------------------------
            # return the height of the right side
            def right_height
                right_start_point = right.first
                right_finish_point = right.last

                right_side_length = right_start_point.distance(right_finish_point)

                return right_side_length
            end # left_height
            #------------------------------------------------------
            # return the height of the left side
            def left_height
                left_start_point = left.first
                left_finish_point = left.last

                left_side_length = left_start_point.distance(left_finish_point)

                return left_side_length
            end # left_height
            #------------------------------------------------------
            # returns the maximum length between the top and the bottom points
            # of the left and right sides
            def height                 
                points = all_points
                lowest_pt = points.first
                min_z = MAX_VALUE
                points.each {|point|
                    if point.z < min_z
                        min_z = point.z
                        lowest_pt = point
                    end # if
                }
                max_z = -MAX_VALUE
                highest_pt = points.first
                points.each {|point|
                    if point.z > max_z
                        max_z = point.z
                        highest_pt = point
                    end # if
                }

                return_value = (highest_pt.z - lowest_pt.z).to_l
            
                return return_value
            end # height
            #------------------------------------------------------
            def lower_shoulder_height
                if right_height < left_height
                    return_value = right_height
                else
                    return_value = left_height
                end # if

                return return_value
            end # lower_shoulder_height
            #------------------------------------------------------
            def upper_shoulder_height                    
                if right_height > left_height
                    return_value = right_height
                else
                    return_value = left_height
                end # if

                return return_value
            end # upper_shoulder_height
            #------------------------------------------------------
            # Returns a length from lower left to lower right
            def width
                return_value = left_most.distance(right_most)

                return return_value
            end # width
            #------------------------------------------------------
            def thickness
                front_start_point = front_corners_ordered.first 
                back_start_point = back_corners_ordered.first
                if back_start_point.y - front_start_point.y < 1
                    count = 0
                    front_corners_ordered.each {|point|puts("Front Point[#{count}]: #{point}")
                        count += 1
                } if DEBUG_POINT_DETAIL
                    count = 0
                    back_corners_ordered.each {|point|puts("Back Point[#{count}]: #{point}")
                        count += 1
                } if DEBUG_POINT_DETAIL
                puts("#{self}:Thickness: #{back_start_point.y - front_start_point.y}") if DEBUG
                end #end if
                return_value = back_start_point.y - front_start_point.y
                
                return return_value
            end # thickness
            #------------------------------------------------------
            def rotate!(x,y,z,radians,rotate_pt)
                vector = Geom::Vector3d.new(x,y,z)
                rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                @object.transform! rotation_transformation
            end #rotate
            #------------------------------------------------------
            def find_faces(type)
                found = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == type}
                if found.count == 0
                    UI.messagebox("ERROR MESSAGE: NO #{type.upcase} FACE FOUND:ITEM[#{@object.definition.name}]")
                else
                    puts("Found #{found.count} #{type} face(s)") if DEBUG_FACE_DETAIL
                end # if
                return found
            end # find_faces
            #------------------------------------------------------
            def entities_in_object
                return @object.definition.entities
            end # entities_in_object
            #------------------------------------------------------
            def current_location
                point = @object.definition.insertion_point
                trans = @object.transformation
                insert_point = point.transform(trans)
                
                return insert_point
            end # current_location
            #------------------------------------------------------
            # returns an array of Point3ds for the exterior face
            def front_corners_ordered
                return corners_ordered(EXTERIOR_FACE)
            end # front_corners_ordered
            #------------------------------------------------------
            # returns an array of Point3ds for the interior face
            def back_corners_ordered
                return corners_ordered(INTERIOR_FACE)
            end # front_corners_ordered
            #------------------------------------------------------
            # Returns an array of Point3D ordered from lower left clockwise
            # <type> is a dictionary entry describing the face to target
            # returns an array of Point3ds for the <type> face
            def corners_ordered(type) 
                # get face
                face = find_faces(type).first

                # get outer loop of face
                new_loop = face.outer_loop.vertices
                return_value = []
                count = 0

                # get an array of Point3Ds  transformed!
                new_loop.each {|point|
                    return_value[count] = point.position
                    count += 1
                } # each
            
                # find the Point3D with the minimum X and minimum z value, lower left corner point
                min_x = MAX_VALUE
                min_z = MAX_VALUE
                count = 0
                min_count = 0
                return_value.each {|point|
                    if ((point.x <= min_x) && (point.z <= min_z))
                        min_x = point.x
                        min_z = point.z
                        min_count = count
                    end # if
                    count += 1
                } # each

                # rotate so that Left Most is in position [0]
                return_value.rotate!(min_count)
                puts("#{type} face points ordered:") if DEBUG_POINT_DETAIL
                count = 0
                return_value.each {|point|
                    puts("[#{count}]: #{point.to_s}") if DEBUG_POINT_DETAIL
                    count += 1
                }
                return return_value
            end # corners_ordered
            #------------------------------------------------------
            # Returns the lowest y value of all corner points
            def min_y(array)
                min_y = MAX_VALUE
                count = 0
                array.each {|point|
                    if point.y < min_y
                        min_y = point.y
                    end # if
                    count += 1
                } # each

                return min_y
            end # min_y
            #------------------------------------------------------
            # Returns the lowest z value of all corner points
            def min_z(array)
                min_z = MAX_VALUE
                count = 0
                array.each {|point|
                    if point.z < min_z
                        min_z = point.z
                    end # if
                    count += 1
                } # each

                return min_z
            end # min_z
            #------------------------------------------------------
            # Returns the Left Bottom Point3D
            def left_most

                if bottom.first.x > bottom.last.x
                    left_pt = bottom.last
                else
                    left_pt = bottom.first
                end # if

                return left_pt
            end # left_most
            #------------------------------------------------------
            # Returns the Right Bottom Point3D
            def right_most
                if bottom.first.x > bottom.last.x
                    right_pt = bottom.first
                else
                    right_pt = bottom.last
                end # if

                return right_pt
            end # left_most
            #------------------------------------------------------
            # Returns all Point3Ds in the object, no order implied
            def all_points
                faces = entities_in_object.select {|entity|(entity.is_a?(Sketchup::Face) == true)}
                count = 0
                points = []
                faces.each {|face| 
                    vertices = face.outer_loop.vertices
                    vertices.each {|vertex|
                        points[count] = vertex.position
                        count += 1
                    } # each
                } # each
                return points
            end # all_points
            #------------------------------------------------------
            def instance_number
                instance = definition_name
                index = instance.index("#")
                if index.nil?
                    return 0
                else
                    return instance[(index+1)..instance.length].to_i
                end # if
            end # instance_number
            #------------------------------------------------------
            def display_information
                puts("Attribute Type: #{@object.get_attribute(SIP_DICTIONARY,TYPE)}") if DEBUG
                puts("Attribute Definition: #{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}") if DEBUG
                puts("Definition: #{@definition}") if DEBUG
                puts("Type: #{@type}") if DEBUG
                puts("Parent: #{@family}") if DEBUG
                if @object.parent.is_a?(Sketchup::Model)
                    puts("Exists in: #{Sketchup.active_model.name}") if DEBUG
                else
                    puts("Exists in: #{@object.parent.name}:#{@object.parent.insertion_point}") if DEBUG
                end # if
                puts("Front Corners Ordered:") if DEBUG
                front_corners_ordered.each {|point|puts point.to_s if DEBUG}
                cd = @object.definition
                db = cd.bounds

                front_LL = db.corner(0)
                front_LR = db.corner(1)
                back_LL = db.corner(2)
                back_LR = db.corner(3)
                front_UL = db.corner(4)
                front_UR = db.corner(5)
                back_UL = db.corner(6)
                back_UR = db.corner(7)

                point = @object.definition.insertion_point
                trans = @object.transformation
                insert_point = point.transform(trans)

                puts("Insertion Point: #{insert_point}") if DEBUG

                puts("Front Lower left: #{front_LL}") if DEBUG
                puts("Front Lower right: #{front_LR}") if DEBUG
                puts("Front Upper left: #{front_UL}") if DEBUG
                puts("Front Upper right: #{front_UR}") if DEBUG
                
                puts("Back Lower left: #{back_LL}") if DEBUG
                puts("Back Lower right: #{back_LR}") if DEBUG
                puts("Back Upper left: #{back_UL}") if DEBUG
                puts("Back Upper right: #{back_UR}") if DEBUG

                puts("Top: #{top}") if DEBUG
                puts("Bottom: #{bottom}") if DEBUG
                puts("Left: #{left}") if DEBUG
                puts("Right: #{right}") if DEBUG
                
                puts("Width: #{width}") if DEBUG
                puts("Thickness: #{thickness}") if DEBUG
                puts("Height: #{height}") if DEBUG
                self.display_dictionaries
            end #display_information
            #------------------------------------------------------
            # Stamp a single face, then assign its type attribute, layer, and material.
            # Returns the created face.
            def draw_face(pts, type, layer, material)
                face = entities_in_object.add_face(pts)
                face.set_attribute SIP_DICTIONARY, TYPE, type
                face.layer = SIP_tools.add_layer(layer)
                SIP_painter.add_materials(face, material, true)
                face
            end # draw_face
            #------------------------------------------------------
            # Draw the six faces of a rectangular (box) wall:
            # exterior, interior, left side, right side, top, bottom.
            def draw_rectangular_faces(width, height, thickness, ext_layer, ext_mat, int_layer, int_mat)
                draw_face([[0,0,0],[width,0,0],[width,0,height],[0,0,height]],                   "exterior",   ext_layer, ext_mat)
                draw_face([[0,thickness,0],[width,thickness,0],[width,thickness,height],[0,thickness,height]], "interior",   int_layer, int_mat)
                draw_face([[width,0,0],[width,thickness,0],[width,thickness,height],[width,0,height]],         "left side",  "1 - Walls - Sides", "side_wall")
                draw_face([[0,0,0],[0,thickness,0],[0,thickness,height],[0,0,height]],             "right side", "1 - Walls - Sides", "side_wall")
                draw_face([[0,0,height],[0,thickness,height],[width,thickness,height],[width,0,height]],       "top",        "1 - Walls - Sides", "side_wall")
                draw_face([[0,0,0],[0,thickness,0],[width,thickness,0],[width,0,0]],               "bottom",     "1 - Walls - Sides", "side_wall")
            end # draw_rectangular_faces
            #------------------------------------------------------
            # Draw the faces of a gable (angled-top) wall.
            # rake is "Right" or "Left"; pitch is rise-per-12 run (numeric).
            # When height == 0.0, the wall is a pure triangle (no shoulder).
            def draw_gable_faces(width, height, thickness, rake, pitch, ext_layer, ext_mat, int_layer, int_mat)
                ridge_height = width * pitch / 12.0

                # exterior face
                ext_pts = [[0,0,0],[width,0,0]]
                if rake == "Right"
                    ext_pts << [width, 0, height + ridge_height]
                    ext_pts << [0, 0, height] unless height == 0.0
                else
                    if height == 0.0
                        ext_pts << [0, 0, ridge_height]
                    else
                        ext_pts << [width, 0, height]
                        ext_pts << [0, 0, height + ridge_height]
                    end
                end
                draw_face(ext_pts, "exterior", ext_layer, ext_mat)

                # interior face — same shape, offset in Y by thickness
                int_pts = [[0,thickness,0],[width,thickness,0]]
                if rake == "Right"
                    int_pts << [width, thickness, height + ridge_height]
                    int_pts << [0, thickness, height] unless height == 0.0
                else
                    if height == 0.0
                        int_pts << [0, thickness, ridge_height]
                    else
                        int_pts << [width, thickness, height]
                        int_pts << [0, thickness, height + ridge_height]
                    end
                end
                draw_face(int_pts, "interior", int_layer, int_mat)

                # right side
                if rake == "Right"
                    draw_face([[width,0,0],[width,thickness,0],[width,thickness,height+ridge_height],[width,0,height+ridge_height]], "right side", "1 - Walls - Sides", "side_wall")
                elsif height > 0
                    draw_face([[width,0,0],[width,thickness,0],[width,thickness,height],[width,0,height]], "right side", "1 - Walls - Sides", "side_wall")
                end

                # left side
                if rake == "Left"
                    draw_face([[0,0,0],[0,thickness,0],[0,thickness,height+ridge_height],[0,0,height+ridge_height]], "left side", "1 - Walls - Sides", "side_wall")
                elsif height > 0.0
                    draw_face([[0,0,0],[0,thickness,0],[0,thickness,height],[0,0,height]], "left side", "1 - Walls - Sides", "side_wall")
                end

                # top (the angled rake face)
                if rake == "Right"
                    draw_face([[0,0,height],[0,thickness,height],[width,thickness,height+ridge_height],[width,0,height+ridge_height]], "top", "1 - Walls - Sides", "side_wall")
                else
                    draw_face([[0,0,height+ridge_height],[0,thickness,height+ridge_height],[width,thickness,height],[width,0,height]], "top", "1 - Walls - Sides", "side_wall")
                end

                # bottom
                draw_face([[0,0,0],[0,thickness,0],[width,thickness,0],[width,0,0]], "bottom", "1 - Walls - Sides", "side_wall")
            end # draw_gable_faces
            #------------------------------------------------------
            # Insert the two standard horizontal electrical chases
            # (outlet height and switch height) spanning the full wall width.
            def add_horizontal_chases(width, thickness)
                center = Geom::Point3d.new(0, thickness/2, CHASE_OUTLET_HEIGHT)
                SIP_echase.new(center: center, family: entities_in_object, length: width, orientation: HORIZONTAL, type: "Horizontal Chase")
                center = Geom::Point3d.new(0, thickness/2, CHASE_SWITCH_HEIGHT)
                SIP_echase.new(center: center, family: entities_in_object, length: width, orientation: HORIZONTAL, type: "Horizontal Chase")
            end # add_horizontal_chases
        end # SIP_object
    end # SIP_structures
end # TLH_Structures_LLC