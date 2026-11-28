module TLH_Structures_LLC
    module SIP_structures
        # SIP_wall class used to walls
        class SIP_complex_wall < SIP_object
            attr_reader :exterior_layer,:interior_layer,:face
            def post_initialize(opts) # called with a Hash by SIP_object#initialize
                @face = opts[:face]
                puts("Initializing face: #{@face}")
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
            end # post_initialize
            #------------------------------------------------------
            def default_layer
                "2 - Building Element - Walls"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Wall"
            end # default_definition
            #------------------------------------------------------
            def default_type
                if face.outer_loop.vertices.count == 3
                    "Cheek Wall"
                else
                    "Complex Wall"
                end # if
            end # default_definition
            #------------------------------------------------------
            def face
                return @face
            end # face
            #------------------------------------------------------
            def face_pts
                count = 0
                pts = []
                face.outer_loop.vertices.each {|vertex|
                    pts[count] = vertex.position
                    count += 1
                }
                puts("Loop:")
                pts.each {|point|puts("(#{point.x.inch},#{point.y.inch},#{point.z.inch})")}
        return pts
            end # face
            #------------------------------------------------------
            def add_faces(width,height,thickness)
                raise NotImplementedError
            end # add_faces
            #------------------------------------------------------
            def add_faces(face,thickness)
                puts("Wall Thickness: #{thickness}")
                #add skin 1
                pts = face_pts
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                SIP_painter.add_materials(face,"ex_wall",true)
                
                #add skin 2
                pt_count = 0
                pts2 = []
                pts.each {|point|
                    pts2[pt_count] = [point.x,point.y+thickness,point.z]#[point[0],point[1]+thickness,point[2]]
                    pt_count +=1
                } # while
                face = entities_in_object.add_face pts2
                face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                SIP_painter.add_materials(face,"in_wall",true)
                
                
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
                    SIP_painter.add_materials(face,"side_wall",true)
                    side_count +=1
                end # while

                return face
            end # add_faces_with_face
            #------------------------------------------------------
            def default_exterior_layer
                @exterior_layer = "1 - Walls - Exterior"
            end # default_exterior_layer
            #------------------------------------------------------
            def default_interior_layer
                @interior_layer = "1 - Walls - Interior"
            end # default_interior_layer
            #------------------------------------------------------
            def exterior_layer
                @exterior_layer
            end # exterior_layer
            #------------------------------------------------------
            def exterior_layer=(layer_name)
                @exterior_layer = layer_name
            end # exterior_layer=
            #------------------------------------------------------
            def interior_layer
                @interior_layer
            end # interior_layer
            #------------------------------------------------------
            def interior_layer=(layer_name)
                @interior_layer = layer_name
            end #interior_layer=
            #------------------------------------------------------
            def left_most
                points = front_corners_ordered

                min_x = MAX_VALUE
                point_count = 0
                min_x_position = 0
                points.each {|point|
                    if point.x < min_x
                        min_x = point.x
                        min_x_position = point_count
                    end # if
                    point_count += 1
                } # each
                min_pts = points.select {|point| point.x == min_x}

                return min_pts # SIP_tools.sort_by_index(min_pts,false,2)
            end # left_most
            #------------------------------------------------------
            def right_most
                points = front_corners_ordered

                max_x = -MAX_VALUE
                point_count = 0
                max_x_position = 0
                points.each {|point|
                    if point.x > max_x
                        max_x = point.x
                        max_x_position = point_count
                    end # if
                    point_count += 1
                } # each
                max_pts = points.select {|point| point.x == max_x}
                
                return max_pts # SIP_tools.sort_by_index(max_pts,false,2)
            end # left_most
            #------------------------------------------------------
            def fill_cheek_with_panels!
                if type == "Cheek Wall"
                    if (left_most.count == 1) && (right_most.count == 2)
                        pts = face_pts
                        apex = left_most.first
                        puts("Left Most:(#{apex.x.inch},#{apex.y.inch},#{apex.z.inch})") if DEBUG
                        # face_pts are already in the wall's coordinates: insert the panel there, not moved again
                        new_panel = SIP_builder.insert_object_with_points(SIP_complex_panel,"Cheek Wall",pts,thickness,0,0,0,0,entities_in_object)
                    else
                    end # if
                else
                end # if
            end # fill_with_panels
            #------------------------------------------------------
            # SC2x (SIP_2x) around the perimeter of a cheek wall, let into the foam between the skins like the
            # other walls' plates: a bottom plate along the sloped bottom edge, a top plate along the sloped top
            # edge (mitred where they meet at the back point), and an end cap on the vertical front edge between
            # the plates. Each is TWO_BY_THICKNESS deep square to its edge. Same triangle as fill_cheek_with_panels!
            # (one point at the left, the vertical front edge on the right).
            def add_cheek_lumber!
                return unless type == "Cheek Wall" && left_most.count == 1 && right_most.count == 2
                apex = left_most.first
                fb, ft = right_most.sort_by { |point| point.z }
                t = TWO_BY_THICKNESS
                center = Geom::Point3d.new((apex.x + fb.x + ft.x) / 3.0, apex.y, (apex.z + fb.z + ft.z) / 3.0)
                # line parallel to p-q, t in toward the middle of the triangle
                inner = lambda { |p, q|
                    v = q - p
                    n = Geom::Vector3d.new(-v.z, 0, v.x)
                    n.normalize!
                    n.reverse! if (center - p).dot(n) < 0
                    [p.offset(n, t), v]
                }
                bottom, top, front = inner.call(fb, apex), inner.call(ft, apex), inner.call(fb, ft)
                front_edge = [fb, ft - fb]
                apex_in = Geom.intersect_line_line(bottom, top)
                bottom_front = Geom.intersect_line_line(bottom, front_edge)
                top_front = Geom.intersect_line_line(top, front_edge)
                bottom_cap = Geom.intersect_line_line(bottom, front)
                top_cap = Geom.intersect_line_line(top, front)
                width = thickness - 2 * SKIN_THICKNESS
                pieces = [["Bottom Plate", [fb, apex, apex_in, bottom_front]],
                          ["Top Plate", [ft, top_front, apex_in, apex]],
                          ["End Cap", [bottom_front, top_front, top_cap, bottom_cap]]]
                pieces.each { |name, pts|
                    SIP_builder.insert_object_with_points(SIP_2x, name, pts.map { |point| [point.x, point.y, point.z] }, width, 0, SKIN_THICKNESS, 0, 0, entities_in_object)
                }
            end # add_cheek_lumber!
            #------------------------------------------------------
            def add_bottom_plate!
                lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,TWO_BY_THICKNESS,thickness-1,0,SKIN_THICKNESS,0,0,entities_in_object)
            end # add_bottom_plate
            #------------------------------------------------------
            def add_top_plate!
                lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,TWO_BY_THICKNESS,thickness-1,0,SKIN_THICKNESS,height-TWO_BY_THICKNESS,0,entities_in_object)
            end # add_top_plate
            #------------------------------------------------------
            def add_end_cap_right!
                lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,thickness-1,width,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
            end # add_end_cap_right
            #------------------------------------------------------
            def add_end_cap_left!
                lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,thickness-1,TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
            end # add_end_cap_left
        end # SIP_wall
    end # SIP_structures
end # TLH_Structures_LLC