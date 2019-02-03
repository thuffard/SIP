module TLH_Structures_LLC
    module SIP_structures
        # SIP_builder plays the role of builder managing the large assemblies: eave_wall, gable wall, and roof
        module SIP_builder
            #------------------------------------------------------
            def self.draw_floor(corners,thickness,orientation)

                # start an undo-able session
                SIP_tools.start_undo("Add Floor",true)

                # add roof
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
            def self.draw_gable_roof(selection,thickness,right_rake_overhang,left_rake_overhang,eave_overhang,eave_style,ridge_overhang,ridge_style,orientation)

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
                        roof.fill_with_panels_vertical!
                    elsif orientation == HORIZONTAL
                        roof.fill_with_panels_horizontal!
                    end # if
                end # if

                # place and rotate wall at insertion point
                roof = SIP_tools.place_tilt_and_orient_roof(roof)

                # end an undo-able session
                SIP_tools.stop_undo

            end # draw_gable_roof
            #------------------------------------------------------
            def self.draw_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line)
                
                # start an undo-able session
                SIP_tools.start_undo("Add Wall",true)

                # add wall
                wall = SIP_wall.new(type:"Eave Wall",definition:"Wall",layer:"2 - Building Element - Walls")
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
            def self.insert_object(class_type,type,length,width,thickness,x,y,z,angle_in_degrees,entities_in_object)

                new_object = class_type.new(family: entities_in_object, type:type)
                new_object.add_faces(length,width,thickness)

                trans_pt = [x,y,z]
                move_transformation = Geom::Transformation.new(trans_pt)
                new_object.object.move! move_transformation

                #puts("Angle to orient lumber: #{angle_in_degrees}")
                    
                new_object.rotate!(0,1,0,angle_in_degrees.degrees,trans_pt)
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
            end # insert_roof_object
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
                new_panel = self.insert_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,0,0,0,0,panel.object.parent.entities)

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
