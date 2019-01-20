module Sketchup
    module Extensions
        # SIP_object base class
        module SIP_structures
            class SIP_object
                attr_reader :type,:layer,:family,:object,:definition
                def initialize(**opts)
                    puts("Initializing SIP_object class!")
                    puts("options: #{opts}")
                    @type = opts[:type] || default_type
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition]
                    @object = opts[:object]
                    @parent = opts[:parent] || default_parent
                    @family = opts[:family] || default_family
                    post_initialize(opts)

                    #purge unused definitions to increase speed and improve nameing
                    definitions = Sketchup.active_model.definitions
                    definitions.purge_unused

                    #puts("I have an object: #{@object.typename}")
                    if @object.nil?
                        object = @family.add_group
                        @object = object.to_component
                        puts("Definition: #{definition}")
                        @object.definition.name = definition
                        @object.layer = SIP_tools.add_layer(layer)
                        @object.name = type
                        @object.set_attribute SIP_DICTIONARY, TYPE, type
                        @object.set_attribute SIP_DICTIONARY, DEFINITION, definition
                        
                        puts("Added:#{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}:type:#{@object.get_attribute(SIP_DICTIONARY,TYPE)}")
                        puts("***********************************************")
                    end # if
                    puts("Found:#{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}:type:#{@object.get_attribute(SIP_DICTIONARY,TYPE)}")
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
                def post_initialize(opts)
                    nil
                end # post_initialize
                #------------------------------------------------------
                def parent
                    @parent
                end # parent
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
                        puts("Parent Name: #{@parent.definition.name}")
                    end # if
                    return @parent
                end # default_parent
                #------------------------------------------------------
                def family
                    @family
                end # family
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
                def type
                    @type
                end # type
                #------------------------------------------------------
                def definition
                    @definition
                end # definition
                #------------------------------------------------------
                def default_layer
                    "Layer0"
                end # default_type
                #------------------------------------------------------
                def layer
                    @layer
                end # layer
                #------------------------------------------------------
                def object=(object)
                    @object = object
                end # object
                #------------------------------------------------------
                def object
                    @object
                end # object
                #------------------------------------------------------
                def definition_name
                    @object.definition.name
                end # object
                #------------------------------------------------------
                def display_dictionaries
                    if @object.attribute_dictionaries.count == 0
                        puts("There are no dictionaries attached to this object")
                        return nil
                    else
                        puts("Attribute Dictionary Names:")
                        @object.attribute_dictionaries.each {|dictionary| puts(dictionary.name)
                            dictionary.each { | key, value |
                                puts "#{key} = #{value}"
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

                    puts("Points on the Top:")
                    count = 0
                    return_value.each {|point| 
                        puts("Point[#{count}] #{point}")
                        count += 1
                    } # each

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

                    puts("Points on the Bottom:")
                    count = 0
                    return_value.each {|point| 
                        puts("Point[#{count}] #{point}")
                        count += 1
                    } # each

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

                    #puts("Points on the Right:")
                    #count = 0
                    #return_value.each {|point| 
                    #    puts("Point[#{count}] #{point}")
                    #    count += 1
                    #} # each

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

                    #puts("Points on the Left:")
                    #count = 0
                    #return_value.each {|point| 
                    #    puts("Point[#{count}] #{point}")
                    #    count += 1
                    #} # each

                    return return_value
                end # left
                #------------------------------------------------------
                # return the height of the right side
                def right_height
                    right_start_point = right.first
                    right_finish_point = right.last

                    right_side_length = right_start_point.distance(right_finish_point)
                    puts("Right Height: #{right_side_length}")

                    return right_side_length
                end # left_height
                #------------------------------------------------------
                # return the height of the left side
                def left_height
                    left_start_point = left.first
                    left_finish_point = left.last

                    left_side_length = left_start_point.distance(left_finish_point)
                    puts("Left Height: #{left_side_length}")
                    return left_side_length
                end # left_height
                #------------------------------------------------------
                # returns the maximum length between the top and the bottom points
                # of the left and right sides
                def height                    
                    if right_height > left_height
                        return_value = right_height
                    else
                        return_value = left_height
                    end # if
                    puts("Height: #{return_value}")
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
                    puts("Width: #{return_value}")

                    return return_value
                end # width
                #------------------------------------------------------
                def thickness
                    points = front_corners_ordered
                    #puts("Front Thickness Point Array:")
                    #points.each {|point|
                    #    puts(point)
                    #}
                    front_start_point = points.first 
                    back_start_point = back_corners_ordered.first
                    #puts("Thickness Points: #{front_start_point}-#{back_start_point}")
                    return_value = front_start_point.distance(back_start_point)#back_start_point.y - front_start_point.y
                    puts("Thickness: #{return_value}")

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
                        UI.messagebox("ERROR MESSAGE: NO EXTERIOR FACE FOUND")
                    else
                        #UI.messagebox("Found #{found.count} #{type} faces")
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
                    return corners_ordered("exterior")
                end # front_corners_ordered
                #------------------------------------------------------
                # returns an array of Point3ds for the interior face
                def back_corners_ordered
                    return corners_ordered("interior")
                end # front_corners_ordered
                #------------------------------------------------------
                # Returns an array of Point3D ordered from lower left clockwise
                # <type> is a dictionary entry describing the face to target
                def corners_ordered(type)
                    # get face
                    
                    face = find_faces(type).first

                    # get transformation of object
                    trans = @object.transformation

                    # get outer loop of face
                    new_loop = face.outer_loop.vertices
                    return_value = []
                    count = 0
                    #puts("Raw Face Points:")
                    # get an array of Point3Ds  transformed!
                    new_loop.each {|point|
                        return_value[count] = point.position#.transform! trans
                        #puts("Face Points[#{count}] #{return_value[count]}")
                        count += 1
                    } # each
                
                    # find the Point3D with the minimum X value
                    min_x = MAX_VALUE
                    min_z = MAX_VALUE
                    count = 0
                    min_count = 0
                    min_x = return_value.select {|point|
                        if ((point.x <= min_x) && (point.z <= min_z))
                            min_x = point.x
                            min_z = point.z
                            min_count = count
                        end # if
                        count += 1
                    } # each

                    # rotate so that Left Most is in position [0]
                    return_value.rotate!(min_count)

                    #count = 0
                    #puts("Ordered Points on the #{type} - Left Most @ position [0]:")
                    #return_value.each {|point|
                    #    puts("Point[#{count}] #{point}")
                    #    count += 1
                    #} # each

                    return return_value
                end # corners_ordered
                #------------------------------------------------------
                # Returns the lowest z value of call corner points
                def min_z(array)
                    min_z = MAX_VALUE
                    count = 0
                    min_x = array.select {|point|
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
                    points = bottom

                    left_pt = points.first
                    
                    distance = MAX_VALUE
                    points.each {|point|
                        if point.distance(left_pt) < distance
                            distance = point.distance(left_pt)
                            left_pt = point
                        end # if
                    }

                    puts("Lower Left: #{left_pt}")
                    return left_pt
                end # left_most
                #------------------------------------------------------
                # Returns the Right Bottom Point3D
                def right_most
                    points = front_corners_ordered
                    right_pt = points.first
                    lookup = min_z(points)
                    points.select! {|point| point.z == lookup}
                    
                    distance = 0
                    points.each {|point|
                        if point.distance(right_pt) > distance
                            distance = point.distance(right_pt)
                            right_pt = point
                        end # if
                    }

                    puts("Lower Right: #{right_pt}")
                    return right_pt
                end # left_most
                #------------------------------------------------------
                def display_information
                    puts("Attribute Type: #{@object.get_attribute(SIP_DICTIONARY,TYPE)}")
                    puts("Attribute Definition: #{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}")
                    puts("Definition: #{@definition}")
                    puts("Type: #{@type}")
                    puts("Parent: #{@family}")
                    puts("Corners ")
                    front_corners_ordered.each {|point|puts point.to_s}
                    puts("Exists in: #{@object.family.name}:#{@object.family.insertion_point}")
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

                    puts("Insertion Point: #{insert_point}")

                    puts("Front Lower left: #{front_LL}")
                    puts("Front Lower right: #{front_LR}")
                    puts("Front Upper left: #{front_UL}")
                    puts("Front Upper right: #{front_UR}")
                    
                    puts("Back Lower left: #{back_LL}")
                    puts("Back Lower right: #{back_LR}")
                    puts("Back Upper left: #{back_UL}")
                    puts("Back Upper right: #{back_UR}")

                    puts("Top: #{top}")
                    puts("Bottom: #{bottom}")
                    puts("Left: #{left}")
                    puts("Right: #{right}")
                    
                    puts("Width: #{width}")
                    puts("Thickness: #{thickness}")
                    puts("Height: #{height}")
                    self.display_dictionaries
                end #display_information
            end # SIP_object
        end # SIP_structures
    end # Extensions
end # Sketchup