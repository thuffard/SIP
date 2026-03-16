module TLH_Structures_LLC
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
                #puts("Width: #{width.inch} - Height: #{height.inch} - Thickness: #{thickness.inch}")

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
                #puts("Panel Thickness: #{panel_thickness}")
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
            # returns the rough size of a blank panel the this panel
            # could be manufactured from
            def blank
                puts("Panel:#{definition_name} Width:#{width} Height: #{height} Thickness: #{thickness}") if DEBUG
                if (width <= 96)
                    if (width <= 96) && (width > 48)
                        blank_width = "8"
                    elsif (width <= 48) && (width > 24)
                        blank_width = "4"
                    elsif (width <= 24)
                        blank_width = "2"
                    end # if
                    result = height.divmod(24)
                    if result.last > 0
                        roundup = 2
                    else
                        roundup = 0
                    end # if
                    blank_height = ([result.first*2+roundup,6].max).to_s
                else
                    if (height <= 96) &&  (height > 48)
                        blank_width = "8"
                    elsif (height <= 48) && (height > 24)
                        blank_width = "4"
                    elsif (height <= 24)
                        blank_width = "2"
                    end # if
                    result = width.divmod(24)
                    if result.last > 0
                        roundup = 2
                    else
                        roundup = 0
                    end # if
 
                    blank_height = ([result.first*2+roundup,6].max).to_s
                end # if

                puts("Blank: #{definition_name} Width: #{blank_width} x #{blank_height}") if DEBUG
                return blank_width + " x " + blank_height
            end # blank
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
            #------------------------------------------------------
            def sip_tape
                return_value = 0
                faces = entities_in_object.select {|entity|
                    ((entity.get_attribute(SIP_DICTIONARY,TYPE) == "left side") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "right side") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "top") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "bottom") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "side"))
                }
                foam_area = 0
                faces.each {|face|
                    foam_area += face.area
                } # each
                return_value = return_value + (foam_area/thickness/12/SIP_TAPE_FACTOR/SIP_TAPE_LENGTH).round(1)
                return return_value
            end # sip_tape
            #------------------------------------------------------
            def sip_seal
                return_value = 0
                faces = entities_in_object.select {|entity|
                    ((entity.get_attribute(SIP_DICTIONARY,TYPE) == "left side") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "right side") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "top") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "bottom") || (entity.get_attribute(SIP_DICTIONARY,TYPE) == "side")) 
                } # select
                foam_area = 0
                face_count = 0
                puts("Faces on #{definition_name}: #{faces.count}") if DEBUG
                faces.each {|face|
                    puts("[#{face_count}]Panel: #{definition_name} Attribute: #{face.get_attribute(SIP_DICTIONARY,TYPE)}") if DEBUG
                    puts("[#{face_count}]Panel: #{definition_name} Foam Area: #{face.area}") if DEBUG
                    foam_area += face.area
                    face_count += 1
                } # each
                puts("Foam Area: #{SIP_SEAL_BEADS*foam_area/thickness/12}")  if DEBUG
                return_value = SIP_tools.roundup(SIP_SEAL_BEADS*foam_area/thickness/12/SIP_SEAL_LENGTH,0)
                puts("SIP Seal per Panel: #{return_value}:#{definition_name}")  if DEBUG
                return return_value
            end # sip_seal
        end # SIP_panel
    end # SIP_structures
end # TLH_Structures_LLC