module Sketchup
    module Extensions
        module SIP_structures
            # SIP_designer is responsible for interacting with the user and coordinating with the SIP_builder module
            module SIP_designer
                #------------------------------------------------------
                def self.eave_wall_prompt(wall_length_default,wall_height_default)
                    model = Sketchup.active_model

                    if not(model.get_attribute(SIP_DICTIONARY,MODEL_SET,false))
                        SIP_draftsman.model_prompt
                    end # if

                    wall_thickness_default = model.get_attribute(SIP_DICTIONARY,WALL_THICKNESS,6.5)
                    wall_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_WALL_THICKNESSES)
                    wall_thickness_str = wall_thickness_prompt_list.text(wall_thickness_default)

                    prompts = ["Wall Length (inches):","Wall Height (inches):",  "Wall Thickness:","Side of House:"]
                    defaults = [wall_length_default.inch,wall_height_default.inch,wall_thickness_str,"Bottom"]
                    list = ["", "", "4 1/2''|6 1/2''","Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP Eave Wall")
                    if not(input == false)
                        input[2] = wall_thickness_prompt_list.convert_from_string(input[2])
                        # prompt changes defaults slightly - adjust if necessary
                        diff_height = wall_height_default - input[1]
                        if diff_height.abs < 0.0625
                            input[1] = wall_height_default
                        end # if
                        diff_length = wall_length_default - input[0]
                        if diff_length.abs < 0.0625
                            input[0] = wall_length_default
                        end # if
                        return input
                    else
                        return nil
                    end # if
                end # wall_prompt
                #------------------------------------------------------
                def self.gable_wall_prompt(wall_length_default,wall_height_default)
                    model = Sketchup.active_model

                    if not(model.get_attribute(SIP_DICTIONARY,MODEL_SET,false))
                        SIP_draftsman.model_prompt
                    end # if

                    wall_thickness_default = model.get_attribute(SIP_DICTIONARY,WALL_THICKNESS,6.5)
                    wall_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_WALL_THICKNESSES)
                    wall_thickness_str = wall_thickness_prompt_list.text(wall_thickness_default)
                    default_pitch = model.get_attribute(SIP_DICTIONARY,ROOF_PITCH,6.0)

                    # setup dialog box
                    prompts = ["Wall Length (inches):","Short Shoulder Height (inches):","Roof Pitch (rise in inches):","Wall Thinckness:","Side of House:","Direction of Rake:","Post @ Left","Post @ Right"]
                    defaults = [wall_length_default.inch,wall_height_default.inch,default_pitch.inch,wall_thickness_str,"Right","Right","No","No"]
                    list = ["", "","","4 1/2''|6 1/2''","Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest","Left|Right","No|Yes","No|Yes"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP Gable Wall")
                    
                    if not(input == false)
                        # set thichness based on user selection in dialog
                        input[3] = wall_thickness_prompt_list.convert_from_string(input[3])

                        # prompt changes defaults slightly - adjust if necessary
                        diff_height = wall_height_default - input[1]
                        if diff_height.abs < 0.0625
                            input[1] = wall_height_default
                        end # if
                        diff_length = wall_length_default - input[0]
                        if diff_length.abs < 0.0625
                            input[0] = wall_length_default
                        end # if
                        return input
                    else
                        return nil
                    end # if
                end # gable_wall_prompt
                #------------------------------------------------------
                def self.what_type_of_wall_prompt
                    prompts = ["What type of wall:"]
                    defaults = ["Eave Wall"]
                    list = ["Eave Wall|Gable Wall|Special Wall"]
                    input = UI.inputbox(prompts, defaults, list, "Type of Wall")
                    if not(input == false)
                        return input
                    else
                        return nil
                    end # if
                end # what_type_of_wall_prompt
                #------------------------------------------------------
                def self.gable_roof_prompt
                    model = Sketchup.active_model

                    
                    if not(model.get_attribute(SIP_DICTIONARY,MODEL_SET,false))
                        SIP_draftsman.model_prompt
                    end # if

                    roof_thickness_default = model.get_attribute(SIP_DICTIONARY,ROOF_THICKNESS,10.25)
                    roof_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_ROOF_THICKNESSES)
                    roof_thickness_str = roof_thickness_prompt_list.text(roof_thickness_default)

                    eave_overhang_default = model.get_attribute(SIP_DICTIONARY,EAVE_OVERHANG,12.0)
                    eave_style_default = model.get_attribute(SIP_DICTIONARY,EAVE_STYLE,SQUARE_CUT)
                    if eave_style_default == SQUARE_CUT
                        eave_style_default = "No"
                    else
                        eave_style_default = "Yes"
                    end # if
                    ridge_overhang_default = model.get_attribute(SIP_DICTIONARY,RIDGE_OVERHANG,0.0)
                    ridge_style_default = model.get_attribute(SIP_DICTIONARY,RIDGE_STYLE,PLUMB_CUT)
                    if ridge_style_default == SQUARE_CUT
                        ridge_style_default = "No"
                    else
                        ridge_style_default = "Yes"
                    end # if
                    left_rake_overhang_default = model.get_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,12.0)
                    right_rake_overhang_default = model.get_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,12.0)
                    
                    prompts = ["Roof Thickness:","Right Rake Overhang (inches)","Left Rake Overhang (inches)","Eave Overhang (inches):","Plumb Cut Eave:","Ridge Overhang (inches):","Plumb Cut Ridge:","Orientation of Panels:"]
                    defaults = [roof_thickness_str,right_rake_overhang_default.inch,left_rake_overhang_default.inch,eave_overhang_default.inch,eave_style_default,ridge_overhang_default.inch,ridge_style_default,"Vertical"]
                    list = ["6 1/2''|8 1/4''|10 1/4''|12 1/4''","","","","No|Yes","","No|Yes","Vertical|Horizontal"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP roof")
                    
                    if not(input == false)
                        input[0] = roof_thickness_prompt_list.convert_from_string(input[0])
                        if input[4] == "Yes"
                            input[4] = PLUMB_CUT
                        else
                            input[4] = SQUARE_CUT
                        end # if 
                        if input[6] == "Yes"
                            input[6] = PLUMB_CUT
                        else
                            input[6] = SQUARE_CUT
                        end # if 
                        return input
                    else
                        return nil
                    end # if
                end # gable_roof_prompt
                #------------------------------------------------------
                def self.new_beam_prompt(beam_length_default)
                    model = Sketchup.active_model
                    
                    if not(model.get_attribute(SIP_DICTIONARY,MODEL_SET,false))
                        SIP_draftsman.model_prompt
                    end # if

                    beam_thickness_list = SIP_prompt_list.new(constant_array: AVAILABLE_BEAM_THICKNESSES) 
                    beam_depth_list = SIP_prompt_list.new(constant_array:AVAILABLE_BEAM_DEPTHS)
                    
                    beam_depth_default = model.get_attribute(SIP_DICTIONARY,STANDARD_BEAM_DEPTH,24)
                    beam_depth_default_str = beam_depth_list.text(beam_depth_default)


                    if not(beam_length_default.nil?)
                        beam_length_default = beam_length_default.to_f
                        prompts = ["Beam Width (inches):","Beam Depth (inches):","Post @ Right:","Post @ Left:","Beam Length (inches):"]
                        defaults = ["5 1/2''",beam_depth_default_str,"Yes","Yes",beam_length_default.inch]
                        list = [beam_thickness_list.prompt,beam_depth_list.prompt,"Yes|No","No|Yes",""]
                        input = UI.inputbox(prompts, defaults, list, "Insert Glulam Beam")
                        
                        if not(input == false)
                            input[0] = beam_thickness_list.convert_from_string(input[0])
                            input[1] = beam_depth_list.convert_from_string(input[1])
     
                            return input
                        else
                            return nil
                        end # if
                    else
                        return nil
                    end # if     
                end # new_beam_prompt
                #------------------------------------------------------
                def self.new_roof_dialog
                    SKETCHUP_CONSOLE.clear
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    # if a face is selected, draw a roof 
                    if selections.single_object? && (selections[0].is_a?(Sketchup::Face))
                        selection = selections[0]
                        normal = selection.normal
                        if normal[2]<0
                            selection.reverse!
                            UI.messagebox("ERROR MESSAGE#{self}: EXPECTING FRONT FACING UP ROOF FACES.  REVERSING FACE")
                        end # if

                        # create a prompt to gather info from user about the new roof
                        input = self.gable_roof_prompt

                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else                       
                            thickness = input[0]
                            right_rake_overhang = input[1]
                            left_rake_overhang = input[2]
                            eave_overhang = input[3]
                            eave_style = input[4]
                            ridge_overhang = input[5]
                            ridge_style = input[6]
                            orientation = input[7]
                            
                            # add roof
                            SIP_builder.draw_gable_roof(selection,thickness,right_rake_overhang,left_rake_overhang,eave_overhang,eave_style,ridge_overhang,ridge_style,orientation) 
                        end # if
                    else
                        UI.messagebox("ERROR MESSAGE#{self}: PLEASE CHOOSE A SINGLE FACE TO CREATE A NEW ROOF")
                    end # if
                end # new_roof_dialog
                #------------------------------------------------------
                def self.new_beam_dialog
                    SKETCHUP_CONSOLE.clear
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    beam_line = SIP_tools.beam_line_selection(selections)
                    rake_point = SIP_tools.lowest_selected_point(selections)
                    # If beam line and a rake point are selecetd, draw a beam with optional posts 
                    if (not(beam_line.nil?) && not(rake_point.nil?))
                        beam_length = SIP_tools.distance_2pts(beam_line[0],beam_line[1])
                        pitch = SIP_tools.find_selected_pitch(selections,beam_line)
                        beam_height = beam_line[0].z
                        
                        input = self.new_beam_prompt(beam_length)
                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else
                            beam_width = input[0]
                            beam_depth = input[1]
                            post_on_right = input[2]
                            post_on_left = input[3]
                            beam_length = input[4]

                            closest_end_of_beam_line = rake_point.project_to_line(beam_line)
                            found_points = beam_line.select {|point|
                                point!=closest_end_of_beam_line
                            } # select
                            furthest_end_of_beam_line = found_points.first
                            new_line_x_offset = closest_end_of_beam_line.x - furthest_end_of_beam_line.x
                            new_line_y_offset = closest_end_of_beam_line.y - furthest_end_of_beam_line.y

                            angle_in_radians = Math::atan(new_line_x_offset/new_line_y_offset)
                            angle_in_degrees = angle_in_radians.radians
              
                            new_line = []                   
                            new_line[0] = Geom::Point3d.new([rake_point.x,rake_point.y,rake_point.z])
                            new_line[1] = Geom::Point3d.new([rake_point.x+new_line_x_offset,rake_point.y+new_line_y_offset,rake_point.z])
                                                    
                            quadrant = SIP_tools.roof_quadrant(new_line,beam_line)
                            rotation_angle_in_degrees = SIP_tools.beam_rotate_angle(quadrant,angle_in_degrees)

                            insert_point = SIP_tools.beam_insert_point(beam_line,rake_point,pitch,beam_depth,beam_width,beam_height,quadrant)

                            post_height = beam_height-beam_depth-(beam_height-(insert_point.z+beam_depth))

                            SIP_tools.start_undo("Add Glulam Beam",true)
                            SIP_builder.insert_roof_object(SIP_glulam,"ridge beam",beam_length,beam_depth,beam_width,insert_point.x,insert_point.y,insert_point.z,0,0,rotation_angle_in_degrees,model.active_entities)

                            move_length_closest_post = beam_width+SKIN_THICKNESS # hypot
                            offset_closest_post = SIP_tools.post_offset_on_beam(beam_line,rake_point,quadrant,move_length_closest_post,angle_in_degrees)

                            move_length_furthest_post = beam_length-SKIN_THICKNESS # hypot
                            offset_furthest_post = SIP_tools.post_offset_on_beam(beam_line,rake_point,quadrant,move_length_furthest_post,angle_in_degrees)

                            if post_on_right == "Yes"
                                SIP_builder.insert_roof_object(SIP_post,"Beam Post",post_height,beam_width,beam_width,insert_point.x+offset_closest_post[0],insert_point.y+offset_closest_post[1],insert_point.z-post_height,0,270,rotation_angle_in_degrees,model.active_entities)
                            end # if
                            if post_on_left == "Yes"
                                SIP_builder.insert_roof_object(SIP_post,"Beam Post",post_height,beam_width,beam_width,insert_point.x+offset_furthest_post[0],insert_point.y+offset_furthest_post[1],insert_point.z-post_height,0,270,rotation_angle_in_degrees,model.active_entities)
                            end #if
                            SIP_tools.stop_undo
                        end # if    
                    else
                        UI.messagebox("ERROR MESSAGE#{self}: Please choose a beam line and an edge on the rake below the beam line.")         
                    end #if                
                end # new_beam_dialog
                #------------------------------------------------------
                def self.new_eave_wall_dialog
                    SKETCHUP_CONSOLE.clear
                    selections = SIP_tools.get_selection
                    selections = selections.select {|entity| entity.is_a?(Sketchup::Edge)}
                    if selections.count > 0
                        wall_line = SIP_tools.wall_line_selection(selections)
                        # If an edge is selected, draw a wall 
                        if not(wall_line.nil?)
                            puts("Found wall line!") if DEBUG
                            wall_length = SIP_tools.distance_2pts(wall_line[0],wall_line[1])
                            if selections.count == 1
                                wall_height = 120.0
                            else
                                wall_height = SIP_tools.find_selected_height(selections)
                                if wall_height.nil?
                                    wall_height = 120.0
                                end # if
                            end # if

                            puts("Wall Length: #{wall_length}") if DEBUG
                            puts("Wall Height: #{wall_height}") if DEBUG

                            input = self.eave_wall_prompt(wall_length,wall_height)
                            if input.nil?
                                puts("Process canceled by user!") if DEBUG
                            else
                                wall_length = input[0]
                                wall_height = input[1]
                                wall_thickness = input[2]
                                side_of_house = input[3]
                                SIP_builder.draw_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line)
                            end # if             
                        end # if
                    else
                        UI.messagebox("ERROR MESSAGE #{self}: Please select a wall line and a height line (height line is optional)")
                    end # if
                end # draw_rectangle_dialog
                #------------------------------------------------------
                def self.new_gable_wall_dialog
                    selections = SIP_tools.get_selection
                    wall_line = SIP_tools.wall_line_selection(selections)
                    # If an edge is selected, draw a wall 
                    if not(wall_line.nil?)
                        wall_length = SIP_tools.distance_2pts(wall_line[0],wall_line[1])
                        if selections.count == 1
                            puts("Default Height") if DEBUG
                            wall_height = 120.0
                        else
                            wall_height = SIP_tools.find_selected_height(selections)
                            if wall_height.nil?
                                wall_height = 120.0
                            end # if
                        end # if

                        puts("Wall Length: #{wall_length}") if DEBUG
                        puts("Wall Height: #{wall_height}") if DEBUG

                        input = self.gable_wall_prompt(wall_length,wall_height)
                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else
                            wall_length = input[0]
                            wall_height = input[1]
                            pitch = input[2]
                            wall_thickness = input[3]
                            side_of_house = input[4]
                            rake = input[5]
                            post_left = input[6]
                            post_right = input[7]
                            SIP_builder.draw_gable_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line,pitch,rake,post_left,post_right)
                        end # if             
                    end # if                    
                end # draw_rectangle_dialog
                #------------------------------------------------------
                def self.test_dialog
                    model = Sketchup.active_model
                    if model.get_attribute(SIP_DICTIONARY,MODEL_SET).nil?
                        SIP_draftsman.model_prompt
                    end # if
                    SIP_carpenter.bevel_object

                end # test_dialog
            end # SIP_designer
        end # SIP_structures
    end # Extensions
end # Sketchup
