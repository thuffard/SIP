# SIP_object base class
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_object
                attr_reader :type,:layer,:parent,:object,:definition
                def initialize(**opts)
                    @type = opts[:type] || default_type
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition]
                    @parent = opts[:parent]
                    @object = opts[:object]
                    post_initialize(opts)

                    #purge unused definitions to increase speed and improve nameing
                    definitions = Sketchup.active_model.definitions
                    definitions.purge_unused

                    if @parent.nil?
                        model = Sketchup.active_model
                        @parent = model.active_entities
                    end #if
                    if @object.nil?
                        object = @parent.add_group
                        @object = object.to_component
                        @object.definition.name = definition
                        @object.layer = SIP_tools.add_layer(layer)
                        @object.name = type
                        @object.set_attribute "attributes", "type", type
                        @object.set_attribute "attributes", "definition", definition
                        
                        puts("Added:#{@object.get_attribute("attributes","definition")}:type:#{@object.get_attribute("attributes","type")}")
                        puts("***********************************************")
                    end # if
                    
                end # initialize
                #------------------------------------------------------
                def copy(sip_object)
                    copied_object = sip_object.object.copy
                    status = copied_object.make_unique
                    new = SIP_panel.new(parent: entities_in_object, 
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
                def top
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.max_points(array,"")
                    return return_value
                end # top
                #------------------------------------------------------
                def bottom
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.min_points(array,"")
                    return return_value
                end # bottom
                #------------------------------------------------------
                def right
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.sort_by_index(array,false,0)
                    max_pt = return_value.last
                    return_value = return_value.select {|point| point[0] == max_pt[0]}
                    return_value = SIP_tools.sort_by_index(return_value,false,2)
                    return return_value
                end # right
                #------------------------------------------------------
                def left
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.sort_by_index(array,true,0)
                    max_pt = return_value.last
                    return_value = return_value.select {|point| point[0] == max_pt[0]}
                    return_value = SIP_tools.sort_by_index(return_value,false,2)
                    return return_value
                end # left
                #------------------------------------------------------
                def height

                    points = front_corners_ordered
                    point_count = points.count
                    left_start_point = points.first
                    left_finish_point = points[1]
                    right_start_point = points.last
                    right_finish_point = points[point_count-2]

                    left_side_length = left_start_point.distance(left_finish_point)
                    right_side_length = right_start_point.distance(right_finish_point)
                    
                    if right_side_length > left_side_length
                        return_value = right_side_length
                    else
                        return_value = left_side_length
                    end # if
                    return return_value
                end # height
                #------------------------------------------------------
                def lower_shoulder_height

                    points = front_corners_ordered
                    point_count = points.count
                    left_start_point = points.first
                    left_finish_point = points[1]
                    right_start_point = points.last
                    right_finish_point = points[point_count-2]


                    left_side_length = left_start_point.distance(left_finish_point)
                    right_side_length = right_start_point.distance(right_finish_point)
                    
                    if right_side_length < left_side_length
                        return_value = right_side_length
                    else
                        return_value = left_side_length
                    end # if

                    return return_value
                end # lower_shoulder_height
                #------------------------------------------------------
                def upper_shoulder_height

                    points = front_corners_ordered
                    point_count = points.count
                    left_start_point = points.first
                    left_finish_point = points[1]
                    right_start_point = points.last
                    right_finish_point = points[point_count-2]


                    left_side_length = left_start_point.distance(left_finish_point)
                    right_side_length = right_start_point.distance(right_finish_point)
                    
                    if right_side_length > left_side_length
                        return_value = right_side_length
                    else
                        return_value = left_side_length
                    end # if

                    return return_value
                end # upper_shoulder_height
                #------------------------------------------------------
                def width
                    points = front_corners_ordered
                    bottom_start_point = points.first
                    bottom_finish_point = points.last
                    return_value = bottom_start_point.distance(bottom_finish_point)

                    return return_value
                end # width
                #------------------------------------------------------
                def thickness
                    points = front_corners_ordered
                    front_start_point = points.first
                    points = back_corners_ordered
                    back_start_point = points.first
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
                    found = entities_in_object.select {|entity| entity.get_attribute("attributes","type") == type}
                    if found.nil?
                        UI.messagebox("ERROR MESSAGE: NO EXTERIOR FACE FOUND")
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
                def front_corners_ordered
                    face = find_faces("exterior").first
    
                    trans = @object.transformation
                    new_loop = face.outer_loop
                    edges = new_loop.edges
                    count = 1
                    return_value = []
                    previous_start = nil
                    edges.each {|edge|
                        start_pt = edge.start.position
                        start_pt.transform! trans
                        end_pt = edge.end.position
                        end_pt.transform! trans
                        if previous_start == start_pt
                            return_value[count-1] = end_pt
                        else
                            return_value[count-1] = start_pt
                        end # if
                        count += 1
                    }
                    case @object.get_attribute("attributes","type")
                        when "End Cap","Wall Spline","Side Bucks","Jack","King","Cripple"
                            return_value.rotate!
                        when "Top Plate","Bottom Plate","SIP","Wall","Bucks","Eave Wall","Gable Wall","Header Panel","Sill Panel"
                    else
                        UI.messagebox("ERROR MESSAGE:#{self}: UNKNOWN TYPE:#{@object.get_attribute("attributes","type")}")
                    end # case

                    return return_value
                end # front_corners_ordered
                #------------------------------------------------------
                def back_corners_ordered
                    face = find_faces("interior").first
    
                    trans = @object.transformation
                    new_loop = face.outer_loop
                    edges = new_loop.edges
                    count = 1
                    return_value = []
                    previous_start = nil
                    edges.each {|edge|
                        start_pt = edge.start.position
                        start_pt.transform! trans
                        end_pt = edge.end.position
                        end_pt.transform! trans
                        if previous_start == start_pt
                            return_value[count-1] = end_pt
                        else
                            return_value[count-1] = start_pt
                        end # if
                        count += 1
                    }
                    case @object.get_attribute("attributes","type")
                        when "End Cap","Wall Spline","Side Bucks","Jack","King","Cripple"
                            return_value.rotate!
                        when "Top Plate","Bottom Plate","SIP","Wall","Bucks","Eave Wall","Gable Wall","Header Panel","Sill Panel"
                else
                        UI.messagebox("ERROR MESSAGE:#{self}: UNKNOWN TYPE:#{@object.get_attribute("attributes","type")}")
                    end # case

                    return return_value
                end # front_corners_ordered
                #------------------------------------------------------
                def left_most
                    points = front_corners_ordered
                    left_pt = points.first
                    distance = @object.parent.insertion_point.distance(left_pt)
                    points.each {|point|
                        if @object.parent.insertion_point.distance(point) < distance
                            left_pt = point
                        end # if
                    }
                    return left_pt
                end
                #------------------------------------------------------
                def right_most
                    points = front_corners_ordered
                    right_pt = points.first
                    distance = @object.parent.insertion_point.distance(right_pt)
                    points.each {|point|
                        if @object.parent.insertion_point.distance(point) > distance
                            right_pt = point
                        end # if
                    }
                    return right_pt
                end
                #------------------------------------------------------
                def display_information
                    puts("Attribute Type: #{@object.get_attribute("attributes","type")}")
                    puts("Attribute Definition: #{@object.get_attribute("attributes","definition")}")
                    puts("Definition: #{@definition}")
                    puts("Type: #{@type}")
                    puts("Parent: #{@parent}")
                    puts("Corners ")
                    front_corners_ordered.each {|point|puts point.to_s}
                    puts("Exists in: #{@object.parent.name}:#{@object.parent.insertion_point}")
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