module Sketchup
    module Extensions
        module SIP_structures
            # SIP_2x class represents all 2x lumber in the model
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
                end # default_layer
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
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"2x_wood",true)
                        
                    #add interior face
                    pts[0] = [0,width,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [0,width,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[4]
                    SIP_painter.add_materials(face,"2x_wood",false)
                    
                    #add side right
                    pts[0] = [length,0,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[1]
                    SIP_painter.add_materials(face,"2x_wood",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [0,width,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[3]
                    SIP_painter.add_materials(face,"2x_wood",false)
                    
                    #add side top
                    pts[0] = [0,0,thickness]
                    pts[1] = [0,width,thickness]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[2]
                    SIP_painter.add_materials(face,"2x_wood",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[0]
                    SIP_painter.add_materials(face,"2x_wood",false)

                    return face                    
                end #add_faces
                #------------------------------------------------------
                def add_faces_with_points(pts, lumber_thickness)
                    # add exterior face
                    puts("2x Thickness: #{lumber_thickness}")
                    #add skin 1
                    SIP_draftsman.display_points_array(pts)
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"2x_wood",true)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    pts.each {|point|
                        pts2[pt_count] = [point[0],point[1]+lumber_thickness,point[2]]
                        pt_count +=1
                    } # while
                    face = entities_in_object.add_face pts2
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[4]
                    SIP_painter.add_materials(face,"2x_wood",true)
                    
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
                        face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[side_count]
                        SIP_painter.add_materials(face,"2x_wood",true)
                            side_count +=1
                    end # while

                    return face
                end # add_faces               
                #------------------------------------------------------
                def mitre_2x(which_end,length)
                    case which_end
                    when START
                    when FINISH
                    end # case
                    
                end # mitre_2x
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup