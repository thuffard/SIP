module Sketchup
    module Extensions
        module SIP_structures
            # SIP_panel class represents the SIPs in the model
            class SIP_panel < SIP_object
                attr_reader #layer:
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "5 - Panels - Walls"
                end # default_layer
                #------------------------------------------------------
                def default_type
                    "SIP"
                end # default_definition
                #------------------------------------------------------
                def default_definition
                    "SIP"
                end # default_definition
                #------------------------------------------------------
                def add_faces(width,height,thickness)
                    #add exterior face
                    puts("Width: #{width} - Height: #{height} - Thickness: #{thickness}")

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [width,0,0]
                    pts[2] = [width,0,height]
                    pts[3] = [0,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                    SIP_painter.add_materials(face,"skin",true)
                        
                    #add interior face
                    pts[0] = [0,thickness,0]
                    pts[1] = [width,thickness,0]
                    pts[2] = [width,thickness,height]
                    pts[3] = [0,thickness,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                    SIP_painter.add_materials(face,"skin",false)
                    
                    #add side right
                    pts[0] = [width,0,0]
                    pts[1] = [width,thickness,0]
                    pts[2] = [width,thickness,height]
                    pts[3] = [width,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "right side"
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [0,thickness,height]
                    pts[3] = [0,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "left side"
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side top
                    pts[0] = [0,0,height]
                    pts[1] = [0,thickness,height]
                    pts[2] = [width,thickness,height]
                    pts[3] = [width,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "top"
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [width,thickness,0]
                    pts[3] = [width,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "bottom"
                    SIP_painter.add_materials(face,"foam",false)
                end # add_panel_faces
                #------------------------------------------------------
                def add_faces_with_points(pts,panel_thickness)
                    puts("Panel Thickness: #{panel_thickness}")
                    #add skin 1
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                    SIP_painter.add_materials(face,"skin",true)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    pts.each {|point|
                        pts2[pt_count] = [point[0],point[1]+panel_thickness,point[2]]
                        pt_count +=1
                    } # while
                    face = entities_in_object.add_face pts2
                    face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                    SIP_painter.add_materials(face,"skin",true)
                    
                   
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
                        face.set_attribute SIP_DICTIONARY, TYPE, "side"
                        SIP_painter.add_materials(face,"foam",true)
                        side_count +=1
                    end # while

                    return face
                end # add_faces_by_points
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
                def bevel_panel!(which_end,angle_in_degrees)
                    # find exterior face
                    faces = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                    face = faces.first
                    # find top edge to mitre
                    edges = face.outer_loop.edges
                    case which_end
                        when "right",TOP_FACE
                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((top.first.on_line?(line)) && (top.last.on_line?(line)))
                            } # select
                        when "left",BOTTOM_FACE
                            edges = edges.select {|edge|
                                line = [edge.start,edge.end]
                                ((bottom.first.on_line?(line)) && (bottom.last.on_line?(line)))
                            } # select
                    end # case
                    edge_to_move = edges.first
                    move_by = SIP_tools.angle_adjacent_to_opposite(angle_in_degrees,thickness)
                    trans = Geom::Transformation.translation([0,0,move_by])
                    entities_in_object.transform_entities(trans, edges)                    
                end # bevel_panel!
            end # SIP_panel
        end # SIP_structures
    end # Extensions
end # Sketchup