# SIP_2x class used framing lumber
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_2x < SIP_object
                attr_reader #layer:
                #------------------------------------------------------
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "5 - PanFraming"
                end
                #------------------------------------------------------
                def default_definition
                    "SC2x"
                end # default_definition
               #------------------------------------------------------
                def add_faces(length,thickness,width)
                    #add exterior face
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [length,0,0]
                    pts[2] = [length,0,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_tools.add_materials(face,"2x_wood",true)
                        
                    #add interior face
                    pts[0] = [0,width,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [0,width,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side right
                    pts[0] = [length,0,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [0,width,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side top
                    pts[0] = [0,0,thickness]
                    pts[1] = [0,width,thickness]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    SIP_tools.add_materials(face,"2x_wood",false)

                    return face                    
                end #add_2x_faces
                #------------------------------------------------------
                def add_faces_with_points(exterior_pts, thickness)
                    interior_pts = []
                    # add exterior face
                    puts("Exterior Points1:")
                    exterior_pts.each {|point| puts point.to_s}

                    face = entities_in_object.add_face exterior_pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_tools.add_materials(face,"2x_wood",false)

                    interior_array_points = SIP_tools.array_of_point_to_array_of_array_points(exterior_pts)
                    interior_pts = SIP_tools.array_of_array_points_to_array_of_point(interior_array_points)

                    puts("Exterior Points2:")
                    exterior_pts.each {|point| puts point.to_s}
                    puts("Interior Points1:")
                    interior_pts.each {|point| puts point.to_s}

                    # add interior face
                    interior_pts.each {|int_point| int_point.y = thickness}
                    face = entities_in_object.add_face interior_pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    puts("Interior Points2:")
                    interior_pts.each {|point| puts point.to_s}


                    # add side faces
                    face_types = ["left side","top","right side","bottom"]
                    face_count = 0
                    point_count = 0
                    side_points = []
                    while point_count < (interior_pts.count)
                        side_points[point_count] = exterior_pts[point_count]
                        side_points[point_count+1] = interior_pts[point_count]
                        point_count += 1
                        side_points[point_count+1] = interior_pts[point_count]
                        side_points[point_count+2] = exterior_pts[point_count]
                        point_count -= 1
                        puts("Side Points:")
                        side_points.each {|point| puts point.to_s}

                        face = entities_in_object.add_face side_points
                        face.set_attribute "attributes", "type", face_types[face_count]
                        SIP_tools.add_materials(face,"2x_wood",false)
                        side_points = []
                        face_count += 1
                    end # while

                    return face
                end # add_2x_by_points                
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup