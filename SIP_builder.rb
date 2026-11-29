module TLH_Structures_LLC
    module SIP_structures
        # SIP_builder plays the role of builder managing the large assemblies: eave_wall, gable wall, and roof
        module SIP_builder
            #------------------------------------------------------
            def self.draw_gable_structure(length,width,height,panel_thickness,pitch)
                model = Sketchup.active_model
                entities = model.active_entities

                SIP_tools.start_undo("Gable Structure",true)

                opposite = SIP_tools.pitch_opposite(pitch, width/2)

                #add floor
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,length,0]
                pts[2] = [width,length,0]
                pts[3] = [width,0,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Floor")

                #add interior walls
                pts = []
                pts[0] = [0+panel_thickness,0+panel_thickness,0]
                pts[1] = [0+panel_thickness,length-panel_thickness,0]
                pts[2] = [width-panel_thickness,length-panel_thickness,0]
                pts[3] = [width-panel_thickness,0+panel_thickness,0]
                face = entities.add_face pts

                #add panel lines
                pts = []
                pts[0] = [0,0+panel_thickness,0]
                pts[1] = [0+panel_thickness,0+panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [0,length-panel_thickness,0]
                pts[1] = [0+panel_thickness,length-panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [width,0+panel_thickness,0]
                pts[1] = [width-panel_thickness,0+panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [width,length-panel_thickness,0]
                pts[1] = [width-panel_thickness,length-panel_thickness,0]
                line = entities.add_line pts

                #add left wall
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,0,height]
                pts[2] = [0,length,height]
                pts[3] = [0,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add right wall
                pts = []
                pts[3] = [width,0,0]
                pts[2] = [width,0,height]
                pts[1] = [width,length,height]
                pts[0] = [width,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add front wall
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,0,height]
                pts[2] = [width/2,0,height+opposite]
                pts[3] = [width,0,height]
                pts[4] = [width,0,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add back wall
                pts = []
                pts[0] = [0,length,0]
                pts[1] = [0,length,height]
                pts[2] = [width/2,length,height+opposite]
                pts[3] = [width,length,height]
                pts[4] = [width,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add back wall
                pts = []
                pts[0] = [0,length,0]
                pts[1] = [0,length,height]
                pts[2] = [width/2,length,height+opposite]
                pts[3] = [width,length,height]
                pts[4] = [width,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add left ceiling
                pts = []
                pts[0] = [0,length,height]
                pts[1] = [width/2,length,height+opposite]
                pts[2] = [width/2,0,height+opposite]
                pts[3] = [0,0,height]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Ceiling")

                #add right ceiling
                pts = []
                pts[0] = [width,length,height]
                pts[1] = [width/2,length,height+opposite]
                pts[2] = [width/2,0,height+opposite]
                pts[3] = [width,0,height]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Ceiling")

                SIP_tools.stop_undo
            end #draw_gable_structure            
            #------------------------------------------------------
            def self.draw_box_structure(length,width,height,panel_thickness)
                model = Sketchup.active_model
                entities = model.active_entities

                SIP_tools.start_undo("Box Structure",true)

                #add floor
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,length,0]
                pts[2] = [width,length,0]
                pts[3] = [width,0,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Floor")

                #add interior walls
                pts = []
                pts[0] = [0+panel_thickness,0+panel_thickness,0]
                pts[1] = [0+panel_thickness,length-panel_thickness,0]
                pts[2] = [width-panel_thickness,length-panel_thickness,0]
                pts[3] = [width-panel_thickness,0+panel_thickness,0]
                face = entities.add_face pts

                #add panel lines
                pts = []
                pts[0] = [0,0+panel_thickness,0]
                pts[1] = [0+panel_thickness,0+panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [0,length-panel_thickness,0]
                pts[1] = [0+panel_thickness,length-panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [width,0+panel_thickness,0]
                pts[1] = [width-panel_thickness,0+panel_thickness,0]
                line = entities.add_line pts

                pts[0] = [width,length-panel_thickness,0]
                pts[1] = [width-panel_thickness,length-panel_thickness,0]
                line = entities.add_line pts

                #add left wall
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,0,height]
                pts[2] = [0,length,height]
                pts[3] = [0,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add right wall
                pts = []
                pts[3] = [width,0,0]
                pts[2] = [width,0,height]
                pts[1] = [width,length,height]
                pts[0] = [width,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add front wall
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [0,0,height]
                pts[2] = [width,0,height]
                pts[3] = [width,0,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add back wall
                pts = []
                pts[0] = [0,length,0]
                pts[1] = [0,length,height]
                pts[2] = [width,length,height]
                pts[3] = [width,length,0]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")

                #add ceiling
                pts = []
                pts[0] = [0,length,height]
                pts[1] = [width,length,height]
                pts[2] = [width,0,height]
                pts[3] = [0,0,height]
                face = entities.add_face pts
                face.layer = SIP_tools.add_layer("1 - Ceiling")

                SIP_tools.stop_undo
            end #draw_box_structure            
            #------------------------------------------------------
            def self.draw_floor(corners,thickness,orientation)

                # start an undo-able session
                SIP_tools.start_undo("Add Floor",true)

                # add roof
                puts("Corners: #{corners}")
                puts("Thickness: #{thickness}")
                floor = SIP_floor.new(type:"Floor",definition:"Floor",layer:"2 - Building Element - Floors",corners:corners,floor_thickness:thickness)

                floor.add_faces
                floor.add_bottom_double_end_caps!
                floor.add_top_double_end_caps!
                floor.add_left_double_end_caps!
                floor.add_right_double_end_caps!
                quadrant = SIP_tools.floor_quadrant(floor.corners)
                case quadrant
                    when "Square"
                        if (orientation == VERTICAL)
                            floor.fill_with_panels_vertical!
                        else
                            floor.fill_with_panels_horizontal!
                        end # if
                    when "SouthEast"
                        if (floor.width > floor.height)
                            if (orientation == VERTICAL)
                                floor.fill_with_panels_vertical!
                            else
                                floor.fill_with_panels_horizontal!
                            end # if
                        else
                            if (orientation == HORIZONTAL)
                                floor.fill_with_panels_vertical!
                            else
                                floor.fill_with_panels_horizontal!
                            end # if                            
                        end # if
                    when "NorthEast"
                        if (floor.width > floor.height)
                            if (orientation == VERTICAL)
                                floor.fill_with_panels_vertical!
                            else
                                floor.fill_with_panels_horizontal!
                            end # if
                        else
                            if (orientation == HORIZONTAL)
                                floor.fill_with_panels_vertical!
                            else
                                floor.fill_with_panels_horizontal!
                            end # if
                        end # if
                end # case
                # place and rotate wall at insertion point
                floor = SIP_tools.place_and_orient_floor(floor)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_floor
            #------------------------------------------------------
            def self.draw_gable_roof(selection,thickness,right_rake_overhang,left_rake_overhang,eave_overhang,eave_style,ridge_overhang,ridge_style,orientation,default_panel_width)

                # start an undo-able session
                SIP_tools.start_undo("Add Roof",true)

                # add roof
                roof = SIP_roof.new(type:"Gable Roof",definition:"Roof",layer:"2 - Building Element - Roofs",ceiling:selection,right_rake_overhang:right_rake_overhang,left_rake_overhang:left_rake_overhang,eave_overhang:eave_overhang,eave_style:eave_style,ridge_overhang:ridge_overhang,ridge_style:ridge_style,roof_thickness:thickness)

                roof.add_faces
                if ((roof.left_type == FLUSH) && (roof.right_type == FLUSH))
                    roof.add_fascia_end_cap!
                    puts("Ridge overhang: #{ridge_overhang}")
                    roof.add_ridge_end_cap! if ridge_overhang > 0
                    roof.add_end_cap_right!
                    roof.add_end_cap_left!
                    if orientation == VERTICAL
                        roof.fill_with_panels_vertical!(default_panel_width)
                    elsif orientation == HORIZONTAL
                        roof.fill_with_panels_horizontal!(default_panel_width)
                    end # if
                end # if

                # place and rotate wall at insertion point
                roof = SIP_tools.place_tilt_and_orient_roof(roof)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_gable_roof
            #------------------------------------------------------
            def self.draw_complex_wall(side_of_house,wall_thickness,wall_face)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Wall",true)
                puts("Sending face: #{wall_face}")
                # add wall
                wall = SIP_complex_wall.new(face:wall_face,definition:"Wall",layer:"2 - Building Element - Walls")
                wall.add_faces(wall_face,wall_thickness)
                #wall.add_bottom_plate!
                #wall.add_top_plate!
                #wall.add_end_cap_right!
                #wall.add_end_cap_left!
                wall.fill_cheek_with_panels!
                wall.add_cheek_lumber!

                # no placing: the wall is built from the face's own points, so it is already where the face is
                # (place_and_orient_wall needed a wall_line this method never had)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_complex_wall
            #------------------------------------------------------
            def self.draw_solid_core_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Solid Core Eave Wall",true)

                # add wall
                wall = SIP_solidcore.new(type:"Solid Core Eave Wall",definition:"Wall",layer:"2 - Building Element - Walls")
                wall.add_faces(wall_length,wall_height,wall_thickness)
                wall.add_bottom_plate!
                wall.add_top_plate!
                wall.add_end_cap_right!
                wall.add_end_cap_left!
                wall.fill_with_panels!

                # place and rotate wall at insertion point
                wall = SIP_tools.place_and_orient_wall(wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_eave_wall
            #------------------------------------------------------
            def self.draw_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line,default_panel_width)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Wall",true)

                # add wall
                wall = SIP_wall.new(type:"Eave Wall",definition:"Wall",layer:"2 - Building Element - Walls")
                wall.add_faces(wall_length,wall_height,wall_thickness)
                wall.add_bottom_plate!
                wall.add_top_plate!
                wall.add_end_cap_right!
                wall.add_end_cap_left!
                wall.fill_with_panels!(default_panel_width)

                # place and rotate wall at insertion point
                wall = SIP_tools.place_and_orient_wall(wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_eave_wall
            #------------------------------------------------------
            def self.draw_solid_core_gable_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line,pitch,rake,post_left,post_right)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Gable Wall",true)

                # add wall
                gable_wall = SIP_solidcore_gable.new(type:"Solid Core Gable Wall",definition:"Wall",layer:"2 - Building Element - Walls",rake:rake,pitch:pitch)
                gable_wall.add_faces(wall_length,wall_height,wall_thickness)

                gable_wall.add_bottom_plate!
                gable_wall.add_top_plate!
                if post_right == "No"
                    gable_wall.add_end_cap_right!
                end # if
                if post_left == "No"
                    gable_wall.add_end_cap_left!
                end # if
                gable_wall.fill_with_panels!


                # place and rotate wall at wall_line
                gable_wall = SIP_tools.place_and_orient_wall(gable_wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_gable_wall
            #------------------------------------------------------
            def self.draw_gable_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line,pitch,rake,post_left,post_right)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Gable Wall",true)

                # add wall
                gable_wall = SIP_gable.new(type:"Gable Wall",definition:"Wall",layer:"2 - Building Element - Walls",rake:rake,pitch:pitch)
                gable_wall.add_faces(wall_length,wall_height,wall_thickness)

                gable_wall.add_bottom_plate!
                gable_wall.add_top_plate!
                if post_right == "No"
                    gable_wall.add_end_cap_right!
                end # if
                if post_left == "No"
                    gable_wall.add_end_cap_left!
                end # if
                gable_wall.fill_with_panels!


                # place and rotate wall at wall_line
                gable_wall = SIP_tools.place_and_orient_wall(gable_wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_gable_wall
            #------------------------------------------------------
            # WHOLE GABLE WALLS (both rakes in one SIP wall; draw_gable_wall above builds one rake)
            #
            #   SIP_builder.draw_gable_wall_from_face(face, thickness, exterior_side: "Front", panel_width: "8ft",
            #       layout: "Left", post_left: "No", post_right: "No")
            #     face: a vertical wall face lying on the OUTSIDE of the exterior skin (the faces models draw it so).
            #       It may be bigger than the gable (a gable over an eave wall in the same plane): the gable is
            #       found from its top edge - the highest point is the apex, each rake is followed down while
            #       it keeps sloping, and where it stops is that end's shoulder. Shoulders may differ, the two
            #       pitches may differ and the apex need not be centred. The bottom is the face's lowest point.
            #       Openings (inner loops) are ignored.
            #     exterior_side: "Front" when the face's front points outside, "Back" when its back does.
            #
            #   SIP_builder.draw_whole_gable_wall(bottom_left, bottom_right, top_points, thickness,
            #       panel_width: "8ft", layout: "Left", post_left: "No", post_right: "No")
            #     For scripts. Points are Point3d or [x, y, z] (inches), on the outside face of the exterior
            #     skin, LEFT and RIGHT AS SEEN FROM OUTSIDE (the wall goes in, behind those points):
            #       bottom_left, bottom_right: the two bottom corners (same height)
            #       top_points: the top edge from left to right: [left_shoulder, apex, right_shoulder], or more
            #         points for a top with more breaks. The first is above bottom_left, the last above
            #         bottom_right.
            #     Example (24' wide, 8' shoulders, 6:12, ridge centred, wall on the south side of a house):
            #       SIP_builder.draw_whole_gable_wall([0,0,0], [288,0,0], [[0,0,96], [144,0,168], [288,0,96]], 6.5)
            #
            #   Both: thickness in inches (6.5 ...); panel_width "4ft" or "8ft" (the widest panel); layout, as seen
            #   from outside: "Left" (panels laid from the left end), "Right", "Joint at apex" (a joint under the
            #   apex: residential, ridge post) or "Centred on apex" (a panel centred on the apex: trussed work);
            #   post_left / post_right "Yes" leaves out that end's end cap. Returns the SIP_whole_gable; its
            #   warnings (a panel too small to add) are printed and also in wall.warnings. Raises ArgumentError
            #   when the face or points don't make a gable.
            def self.draw_gable_wall_from_face(face, wall_thickness, exterior_side: "Front", panel_width: "8ft", layout: "Left", post_left: "No", post_right: "No")
                g = self.gable_from_face(face, exterior_side)
                self.draw_whole_gable_wall(g[:bottom_left], g[:bottom_right], g[:top], wall_thickness,
                    panel_width: panel_width, layout: layout, post_left: post_left, post_right: post_right)
            end # draw_gable_wall_from_face
            #------------------------------------------------------
            # The gable in a face, as draw_whole_gable_wall's points: {bottom_left:, bottom_right:, top:}
            def self.gable_from_face(face, exterior_side = "Front")
                raise ArgumentError, "Please select a face." unless face.is_a?(Sketchup::Face)
                outward = face.normal
                outward.reverse! if exterior_side.to_s.downcase.start_with?("back")
                raise ArgumentError, "The face is not vertical: select a wall face." if outward.z.abs > 0.001
                outward = Geom::Vector3d.new(outward.x, outward.y, 0).normalize
                along = outward.reverse.cross(Z_AXIS) # left to right as seen from outside
                p0 = face.outer_loop.vertices.first.position
                loop2d = face.outer_loop.vertices.map { |v| p = v.position; [(p - p0).dot(along), p.z] }
                g = SIP_gable_geometry.find_gable(loop2d)
                world = lambda { |u, z| Geom::Point3d.new(p0.x + along.x * u, p0.y + along.y * u, z) }
                { bottom_left: world.call(g[:left], g[:bottom]), bottom_right: world.call(g[:right], g[:bottom]),
                  top: g[:top].map { |u, z| world.call(u, z) } }
            end # gable_from_face
            #------------------------------------------------------
            def self.draw_whole_gable_wall(bottom_left, bottom_right, top_points, wall_thickness, panel_width: "8ft", layout: "Left", post_left: "No", post_right: "No")
                bl = Geom::Point3d.new(bottom_left)
                br = Geom::Point3d.new(bottom_right)
                along = Geom::Vector3d.new(br.x - bl.x, br.y - bl.y, 0)
                raise ArgumentError, "The bottom corners are less than 1\" apart." if along.length < 1
                if (br.z - bl.z).abs > 0.0625
                    puts("WARNING: the bottom corners are at different heights (#{(br.z - bl.z).round(4)}\"); using the left one.")
                end # if
                width = along.length.to_f
                along.normalize!
                top = top_points.map { |p| p = Geom::Point3d.new(p); [(p - bl).dot(along), p.z - bl.z] }
                top = SIP_gable_geometry.check_top_line(top, width, SIP_whole_gable::MIN_SHOULDER)
                inward = Z_AXIS.cross(along)

                model = Sketchup.active_model
                SIP_tools.start_undo("Add Whole Gable Wall", true)
                begin
                    wall = SIP_whole_gable.new(wall_width: width, top_line: top)
                    wall.add_faces(wall_thickness)
                    wall.add_bottom_plate!
                    wall.add_top_plates!
                    wall.add_end_cap_left! if post_left.to_s.downcase != "yes"
                    wall.add_end_cap_right! if post_right.to_s.downcase != "yes"
                    wall.fill_with_panels!(panel_width, layout)
                    wall.object.set_attribute SIP_DICTIONARY, "gable builder", "whole"
                    wall.object.set_attribute SIP_DICTIONARY, "panel layout", layout.to_s

                    # place: the wall's own origin is its bottom-left outside corner
                    wall.object.transform!(Geom::Transformation.axes(bl, along, inward, Z_AXIS))
                rescue StandardError
                    model.abort_operation
                    raise
                end # begin
                SIP_tools.stop_undo
                wall.report(layout)
                wall
            end # draw_whole_gable_wall
            #------------------------------------------------------
            def self.draw_stick_gable_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line,pitch,rake,post_left,post_right)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Gable Wall",true)

                # add wall
                gable_wall = Stick_gable.new(type:"Stick Gable Wall",definition:"Wall",layer:"2 - Building Element - Framing",rake:rake,pitch:pitch)
                gable_wall.add_faces(wall_length,wall_height,wall_thickness)

                gable_wall.add_bottom_plate!
                gable_wall.add_top_plate!
                if post_right == "No"
                    gable_wall.add_end_cap_right!
                end # if
                if post_left == "No"
                    gable_wall.add_end_cap_left!
                end # if
                gable_wall.fill_with_studs!


                # place and rotate wall at wall_line
                gable_wall = SIP_tools.place_and_orient_wall(gable_wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_stick_gable_wall
            #------------------------------------------------------
            def self.draw_stick_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Stick Wall",true)

                # add wall
                stick_wall = Stick_eave.new(type:"Stick Wall",definition:"Wall",layer:"2 - Building Element - Framing")
                stick_wall.add_faces(wall_length,wall_height,wall_thickness)

                stick_wall.add_bottom_plate!
                stick_wall.add_top_plates!
                #stick_wall.add_end_cap_right!
                #stick_wall.add_end_cap_left!
                stick_wall.fill_with_studs!


                # place and rotate wall at wall_line
                stick_wall = SIP_tools.place_and_orient_wall(stick_wall,wall_line,side_of_house)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_stick_wall
            #------------------------------------------------------
            def self.insert_object(class_type,type,length,width,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)

                new_object = class_type.new(family: entities_in_object, type:type)
                new_object.add_faces(length,width,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                #puts("Angle to orient lumber: #{angle_in_degrees}")
                    
                new_object.rotate!(1,0,0,angle_in_degrees_x_plane.degrees,trans_pt)
                new_object.rotate!(0,1,0,angle_in_degrees_y_plane.degrees,trans_pt)
                new_object.rotate!(0,0,1,angle_in_degrees_z_plane.degrees,trans_pt)

                return new_object
            end #insert_object
            #------------------------------------------------------
            def self.insert_object_with_points(class_type,type,pts,thickness,x,y,z,angle_in_degrees,entities_in_object)
                new_object = class_type.new(family: entities_in_object, type:type)
                new_object.add_faces_with_points(pts,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation
                new_object.rotate!(0,1,0,angle_in_degrees.degrees,trans_pt)

                return new_object                    
            end # insert_object_with_points
            #------------------------------------------------------
            def self.insert_roof_object(class_type,type,length,width,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)

                if class_type == SIP_panel
                    layer = "5 - Panels - Roof"
                else
                    layer = nil
                end # if
                new_object = class_type.new(family: entities_in_object, type:type,layer:layer)
                new_object.add_faces(length,width,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                new_object.rotate!(1,0,0,angle_in_degrees_x_plane.degrees,trans_pt)
                new_object.rotate!(0,1,0,angle_in_degrees_y_plane.degrees,trans_pt)
                new_object.rotate!(0,0,1,angle_in_degrees_z_plane.degrees,trans_pt)

                return new_object
            end # insert_roof_object
            #------------------------------------------------------
            def self.insert_roof_object_with_points(class_type,type,pts,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)
                if class_type == SIP_panel
                    layer = "5 - Panels - Roof"
                else
                    layer = nil
                end # if

                if angle_in_degrees_x_plane == 270
                    new_object = class_type.new(family: entities_in_object, type:type, layer:layer)
                else
                    new_object = class_type.new(family: entities_in_object, type:type, layer:layer, definition:"PC2x")
                end # if
                new_object.add_faces_with_points(pts,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                new_object.rotate!(1,0,0,angle_in_degrees_x_plane.degrees,trans_pt)
                new_object.rotate!(0,1,0,angle_in_degrees_y_plane.degrees,trans_pt)
                new_object.rotate!(0,0,1,angle_in_degrees_z_plane.degrees,trans_pt)

                return new_object                    
            end # insert_object_with_points
            #------------------------------------------------------
            def self.add_roof_panel_next_to_current(panel,direction,new_panel_width)
                #add panel
                if direction == COPY_TO_RIGHT
                    move_by = [panel.current_location.x+panel.width+GAP,panel.current_location.y,panel.thickness]
                elsif direction == COPY_TO_LEFT
                    move_by = [-(panel.current_location.x+panel.width+GAP),current_location.y,panel.thickness]
                end # if
                new_panel = self.insert_roof_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,move_by[0],move_by[1],move_by[2],270,0,0,panel.object.parent.entities)

                return new_panel
            end #add_panel_next_to_current
            #------------------------------------------------------
            def self.insert_floor_object(class_type,type,length,width,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)

                if class_type == SIP_panel
                    layer = "5 - Panels - Floors"
                else
                    layer = nil
                end # if
                new_object = class_type.new(family: entities_in_object, type:type,layer:layer)
                new_object.add_faces(length,width,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                new_object.rotate!(1,0,0,angle_in_degrees_x_plane.degrees,trans_pt)
                new_object.rotate!(0,1,0,angle_in_degrees_y_plane.degrees,trans_pt)
                new_object.rotate!(0,0,1,angle_in_degrees_z_plane.degrees,trans_pt)

                return new_object
            end # insert_floor_object
            #------------------------------------------------------
            def self.insert_floor_object_with_points(class_type,type,pts,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)
                if class_type == SIP_panel
                    layer = "5 - Panels - Floors"
                else
                    layer = nil
                end # if

                if angle_in_degrees_x_plane == 270
                    new_object = class_type.new(family: entities_in_object, type:type, layer:layer)
                else
                    new_object = class_type.new(family: entities_in_object, type:type, layer:layer, definition:"PC2x")
                end # if
                new_object.add_faces_with_points(pts,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                new_object.rotate!(1,0,0,angle_in_degrees_x_plane.degrees,trans_pt)
                new_object.rotate!(0,1,0,angle_in_degrees_y_plane.degrees,trans_pt)
                new_object.rotate!(0,0,1,angle_in_degrees_z_plane.degrees,trans_pt)

                return new_object                    
            end # insert_object_with_points
            #------------------------------------------------------
            def self.add_floor_panel_next_to_current(panel,direction,new_panel_width)
                #add panel
                if direction == COPY_TO_RIGHT
                    move_by = [panel.current_location.x+panel.width+GAP,panel.current_location.y,0]
                elsif direction == COPY_TO_LEFT
                    move_by = [-(panel.current_location.x+panel.width+GAP),current_location.y,0]
                end # if
                new_panel = self.insert_floor_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,move_by[0],move_by[1],move_by[2],270,0,0,panel.object.parent.entities)

                return new_panel
            end #add_panel_next_to_current
            #------------------------------------------------------
            def self.add_panel_next_to_current(panel,direction,new_panel_width)
                #add panel
                new_panel = self.insert_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,0,0,0,0,0,0,panel.object.parent.entities)

                if direction == COPY_TO_RIGHT
                    move_by = [panel.current_location.x+panel.width+GAP,0,0]
                elsif direction == COPY_TO_LEFT
                    move_by = [-(panel.current_location.x+new_panel.width+GAP),0,0]
                end # if
                move_transformation = Geom::Transformation.new(move_by)
                new_panel.object.move! move_transformation
                
                return new_panel
            end #add_panel_next_to_current
            #------------------------------------------------------
            def self.add_chase_in_wall()
                
            end # add_chase_in_wall
        end # SIP_builder
    end # SIP_structures
end # TLH_Structures_LLC
