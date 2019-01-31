module Sketchup
    module Extensions
        module SIP_structures
            # SIP_window class used to represent windows
            class SIP_window < SIP_object
                attr_reader #layer:
                #------------------------------------------------------
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "4 - Window"
                end
                #------------------------------------------------------
                def default_definition
                    "Window"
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
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"window or door",true)
                        
                    #add interior face
                    pts[0] = [0,width,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [0,width,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[4]
                    SIP_painter.add_materials(face,"window or door",false)
                    
                    #add top
                    pts[0] = [length,0,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[1]
                    SIP_painter.add_materials(face,"window or door",false)
                    
                    #add bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [0,width,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[3]
                    SIP_painter.add_materials(face,"window or door",false)
                    
                    #add left side
                    pts[0] = [0,0,thickness]
                    pts[1] = [0,width,thickness]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[0]
                    SIP_painter.add_materials(face,"window or door",false)
                    
                    #add right side
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[2]
                    SIP_painter.add_materials(face,"window or door",false)

                    return face                    
                end #add_faces
                #------------------------------------------------------
                def add_faces_with_points(pts, thickness)
                    # add exterior
                    SIP_tools.display_points_array(pts)
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"window or door",true)
                    
                    # add interior
                    pt_count = 0
                    pts2 = []
                    pts.each {|point|
                        pts2[pt_count] = [point[0],point[1]+thickness,point[2]]
                        pt_count +=1
                    } # while
                    face = entities_in_object.add_face pts2
                    face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[4]
                    SIP_painter.add_materials(face,"window or door",true)
                    
                    #add sides
                    side_count = 0
                    side_pts = []
                    
                    while side_count < pts.count
                        side_pts[0] = pts[side_count]
                        side_pts[1] = pts2[side_count]
                        if side_count == (pts.count-1)
                            side_pts[2] = pts2[0]
                            side_pts[3] = pts[0]
                        elsif
                            side_pts[2] = pts2[side_count+1]
                            side_pts[3] = pts[side_count+1]
                        end
                        face = entities_in_object.add_face side_pts
                        face.set_attribute SIP_DICTIONARY, TYPE, DOOR_WINDOW_SIDE_NAMES[side_count]
                        SIP_painter.add_materials(face,"window or door",true)
                            side_count +=1
                    end # while

                    return face
                end # add_faces_with_points
                #------------------------------------------------------
                # returns the greater of the "exterior" face area and the
                # "interior" face area
                def area
                    face_areas = []
                    exterior_face = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                    interior_face = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
                    face_areas[0] = exterior_face.first.area/144
                    face_areas[1] = interior_face.first.area/144

                    return face_areas.max
                end # area
                #------------------------------------------------------
                # returns a stong with the dimensions of the window
                def ro
                    width_str = width.to_s
                    height_str = height.to_s
                    ro = width_str+" x "+height_str

                    return ro
                end # ro
            end # SIP_window
        end # SIP_structures
    end # Extensions
end # Sketchup