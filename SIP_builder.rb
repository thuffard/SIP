module Sketchup
    module Extensions
        module SIP_structures
            # SIP_builder plays the role of builder
            module SIP_builder
                #------------------------------------------------------
                def self.draw_gable_roof(selection,thickness,eave_overhang,right_rake_overhang,left_rake_overhang,eave_style,orientation)

                    # start an undo-able session
                    SIP_tools.start_undo("Add Roof",true)

                    # add roof
                    roof = SIP_roof.new(type:"Gable Roof",definition:"Roof",layer:"2 - Building Element - Roofs",ceiling:selection,eave_overhang:eave_overhang,right_rake_overhang:right_rake_overhang,left_rake_overhang:left_rake_overhang,eave_style:eave_style,thickness:thickness)

                    roof.add_faces
                    if ((roof.left_type == FLUSH) && (roof.right_type == FLUSH))
                        roof.add_fascia_end_cap!
                        #roof.add_top_plate!roof
                        roof.add_end_cap_right!
                        roof.add_end_cap_left!
                        roof.fill_with_panels!(orientation)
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

                    new_object = class_type.new(parent: entities_in_object, type:type)
                    new_object.add_faces(length,width,thickness)

                    trans_pt = [x,y,z]
                    move_transformation = Geom::Transformation.new(trans_pt)
                    new_object.object.move! move_transformation

                    puts("Angle to orient lumber: #{angle_in_degrees}")
                     
                    new_object.rotate!(0,1,0,angle_in_degrees.degrees,trans_pt)
                    return new_object
                end #insert_object
                #------------------------------------------------------
                def self.insert_object_with_points(class_type,type,pts,thickness,x,y,z,angle_in_degrees,entities_in_object)
                    new_object = class_type.new(parent: entities_in_object, type:type)
                    new_object.add_faces_with_points(pts,thickness)

                    trans_pt = [x,y,z]
                    move_transformation = Geom::Transformation.new(trans_pt)
                    new_object.object.move! move_transformation
                    new_object.rotate!(0,1,0,angle_in_degrees.degrees,trans_pt)

                    return new_object                    
                end # insert_object_with_points
                #------------------------------------------------------
                def self.insert_roof_object(class_type,type,length,width,thickness,x,y,z,plumb_angle_in_degrees,angle_in_degrees,entities_in_object)

                    new_object = class_type.new(parent: entities_in_object, type:type)
                    new_object.add_faces(length,width,thickness)

                    trans_pt = [x,y,z]
                    move_transformation = Geom::Transformation.new(trans_pt)
                    new_object.object.move! move_transformation

                    new_object.rotate!(1,0,0,plumb_angle_in_degrees.degrees,trans_pt)
                    new_object.rotate!(0,0,1,angle_in_degrees.degrees,trans_pt)
                    return new_object
                end #insert_object
                #------------------------------------------------------
                def self.insert_roof_object_with_points(class_type,type,pts,thickness,x,y,z,plumb_angle_in_degrees,angle_in_degrees,entities_in_object)
                    new_object = class_type.new(parent: entities_in_object, type:type)
                    new_object.add_faces_with_points(pts,thickness)

                    trans_pt = [x,y,z]
                    move_transformation = Geom::Transformation.new(trans_pt)
                    new_object.object.move! move_transformation

                    new_object.rotate!(1,0,0,plumb_angle_in_degrees.degrees,trans_pt)
                    new_object.rotate!(0,0,1,angle_in_degrees.degrees,trans_pt)

                    return new_object                    
                end # insert_object_with_points
                #------------------------------------------------------
                def self.add_roof_panel_next_to_current(panel,direction,new_panel_width)
                    #add panel
                    if direction == "Right"
                        puts("Move by: #{(panel.width+GAP).inch}")
                        move_by = [panel.current_location.x+panel.width+GAP,panel.current_location.y,panel.thickness]
                    else
                        move_by = [-(panel.current_location.x+new_panel.width+GAP),current_location.y,panel.thickness]
                    end # if
                    new_panel = self.insert_roof_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,move_by[0],move_by[1],move_by[2],270,0,panel.object.parent.entities)

                    return new_panel
                end #add_panel_next_to_current
                #------------------------------------------------------
                def self.add_panel_next_to_current(panel,direction,new_panel_width)
                    #add panel
                    new_panel = self.insert_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,0,0,0,0,panel.object.parent.entities)

                    if direction == "Right"
                        move_by = [panel.current_location.x+panel.width+GAP,0,0]
                    else
                        move_by = [-(panel.current_location.x+new_panel.width+GAP),0,0]
                    end # if
                    move_transformation = Geom::Transformation.new(move_by)
                    new_panel.object.move! move_transformation
                    
                    return new_panel
                end #add_panel_next_to_current
                #------------------------------------------------------
                def self.flip_all_in_wall
                    entity = SIP_tools.get_first_selection
                    definition = entity.get_attribute("attributes", DEFINITION)
                    if definition == "Wall"
                        type = entity.get_attribute("attributes", TYPE)
                        wall =SIP_object.new(type:type,object:entity,definition:"Wall")                            
                        found_array = wall.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                        point = Geom::Point3d.new(wall.width/2,0,0)
                        tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                        found_array.each {|entity|entity.transform!(tr)}
                    else
                        UI.messagebox("ERROR MESSAGE: THE OBJECT YOU SELECTED NEEDS TO BE A WALL. FOUND: #{type}")
                    end # if                  
                end # flip_all_in_wall
            end # SIP_builder
        end # SIP_structures
    end # Extensions
end # Sketchup
