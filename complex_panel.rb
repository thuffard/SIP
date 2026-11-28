module TLH_Structures_LLC
    module SIP_structures
        # SIP_complex_panel class represents the SIPs in the model
        class SIP_complex_panel < SIP_object
            attr_reader #layer:
            def post_initialize(opts) # called with a Hash by SIP_object#initialize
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
                "SIP Complex"
            end # default_definition
            #------------------------------------------------------
            def default_definition
                "SIP"
            end # default_definition
            #------------------------------------------------------
            def add_faces(width,height,thickness)
                raise NotImplementedError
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
            end # add_faces_with_face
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
                raise NotImplementedError
            end # blank
            #------------------------------------------------------
            def bevel_panel!(which_end,angle_in_degrees)
                raise NotImplementedError
            end # bevel_panel!
        end # SIP_complex_panel
    end # SIP_structures
end # TLH_Structures_LLC