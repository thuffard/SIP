module Sketchup
    module Extensions
        module SIP_structures
            class SIP_bs < SIP_object
                attr_reader #layer:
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
                    "BS"
                end # default_definition
                #------------------------------------------------------
                def add_BS_faces(length,width,thickness,x,y,z)
                    #defaul insertion point
                    #add exterior face
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+length,y,z]
                    pts[2] = [x+length,y,z+width]
                    pts[3] = [x,y,z+width]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_utils.add_materials(face,"skin",true)
                        
                    #add interior face
                    pts[0] = [x,y+thickness,z]
                    pts[1] = [x+length,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z+width]
                    pts[3] = [x,y+thickness,z+width]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_utils.add_materials(face,"skin",false)
                    
                    #add side right
                    pts[0] = [x+length,y,z]
                    pts[1] = [x+length,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z+width]
                    pts[3] = [x+length,y,z+width]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    SIP_utils.add_materials(face,"foam",false)
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x,y+thickness,z+width]
                    pts[3] = [x,y,z+width]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    SIP_utils.add_materials(face,"foam",false)
                    
                    #add side top
                    pts[0] = [x,y,z+width]
                    pts[1] = [x,y+thickness,z+width]
                    pts[2] = [x+length,y+thickness,z+width]
                    pts[3] = [x+length,y,z+width]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    SIP_utils.add_materials(face,"foam",false)
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z]
                    pts[3] = [x+length,y,z]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    SIP_utils.add_materials(face,"foam",false)
                end # add_BS_faces
                #------------------------------------------------------
                def add_bs_faces_by_points(parent,pts,thickness)
                    #add skin 1
                    face = SIP_utils.add_face(parent,pts,"skin",false)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    while pt_count < pts.count
                        pts2[pt_count] = [pts[pt_count].x, pts[pt_count].y+thickness,pts[pt_count].z]
                        pt_count +=1
                    end # while
                    face = SIP_utils.add_face(parent,pts2,"skin",true)
                    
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
                        face = SIP_utils.add_face(parent,side_pts,"foam",false)
                        side_count +=1
                    end # while
                    return face
                end # add_bs_by_points
            end # SIP_bs
        end # SIP_structures
    end # Extensions
end # Sketchup