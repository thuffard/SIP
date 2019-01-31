module Sketchup
    module Extensions
        module SIP_structures
            #SIP_bs class represents all block splines in the model
            class SIP_bs < SIP_object
                attr_reader #layer:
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
                    "BS"
                end # default_definition
                #------------------------------------------------------
                def add_faces(length,width,thickness)
                    #add exterior face
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [length,0,0]
                    pts[2] = [length,0,width]
                    pts[3] = [0,0,width]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"skin",true)
                        
                    #add interior face
                    pts[0] = [0,thickness,0]
                    pts[1] = [length,thickness,0]
                    pts[2] = [length,thickness,width]
                    pts[3] = [0,thickness,width]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[4]
                    SIP_painter.add_materials(face,"skin",false)
                    
                    #add side right
                    pts[0] = [length,0,0]
                    pts[1] = [length,thickness,0]
                    pts[2] = [length,thickness,width]
                    pts[3] = [length,0,width]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[1]
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [0,thickness,width]
                    pts[3] = [0,0,width]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[3]
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side top
                    pts[0] = [0,0,width]
                    pts[1] = [0,thickness,width]
                    pts[2] = [length,thickness,width]
                    pts[3] = [length,0,width]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[2]
                    SIP_painter.add_materials(face,"foam",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [length,thickness,0]
                    pts[3] = [length,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[0]
                    SIP_painter.add_materials(face,"foam",false)
                end # add_faces
                #------------------------------------------------------
                def add_faces_with_points(pts,bs_thickness)
                    puts("BS Thickness: #{bs_thickness}")
                    #add skin 1
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[5]
                    SIP_painter.add_materials(face,"skin",true)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    pts.each {|point|
                        pts2[pt_count] = [point[0],point[1]+bs_thickness,point[2]]
                        pt_count +=1
                    } # while
                    face = entities_in_object.add_face pts2
                    face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[4]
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
                        face.set_attribute SIP_DICTIONARY, TYPE, LUMBER_SIDE_NAMES[side_count]
                        SIP_painter.add_materials(face,"foam",true)
                            side_count +=1
                    end # while
                    
                    return face
                end # add_faces_with_points
                #------------------------------------------------------
                # returns even lengths
                def purchase_length
                    purchase = width.to_f/12
                    result = purchase.divmod(1)
                    if result[1]>0
                        purchase = result[0]+1
                    else
                        purchase = result[0]
                    end # if
                    result = purchase.divmod(2)
                    if result[1]>0
                        purchase = purchase+1
                    end # if
                    return (purchase*12).to_l
                end # purchase_length
                #------------------------------------------------------
                def purchase_type
                    lumber_size = [11.25,9.25,7.25,5.5,3.5]
                    lumber = ["BS-12","BS-10","BS-8","BS-6","BS-4"]
                    points = corners_ordered("start")
                    count = 1
                    width = (points[3].y - points[1].y).abs
                    index = lumber_size.find_index{|value| value < width}
                    return lumber[index-1]
                end # purchase_type
                #------------------------------------------------------
                def mitre_bs!(which_end,angle_in_degrees)
                    # find exterior face
                    faces = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                    face = faces.first
                    # find top edge to mitre
                    edges = face.outer_loop.edges
                    case which_end
                    when "right",TOP_FACE
                        edges = edges.select {|edge| 
                            line = [edge.start,edge.end]
                            ((right.first.on_line?(line)) && (right.last.on_line?(line)))
                        } # select
                    when "left",BOTTOM_FACE
                        edges = edges.select {|edge| 
                            line = [edge.start,edge.end]
                            ((left.first.on_line?(line)) && (left.last.on_line?(line)))
                        } # select
                    end # if                        
                    edge_to_move = edges.first
                    move_by = SIP_tools.angle_adjacent_to_opposite(angle_in_degrees,thickness)
                    trans = Geom::Transformation.translation([move_by,0,0])
                    entities_in_object.transform_entities(trans, edges)                    
                end # mitre_bs
            end # SIP_bs
        end # SIP_structures
    end # Extensions
end # Sketchup