module Sketchup
    module Extensions
        module SIP_structures
            #SIP_designer is responsible for interacting with the user and coordinating with the SIP_builder module
            module SIP_designer
                #------------------------------------------------------
                def self.eave_wall_prompt(wall_length_default,wall_height_default)
                    prompts = ["Wall Length (inches):","Wall Height (inches):",  "Wall Thickness:","Side of House:"]
                    defaults = [wall_length_default,wall_height_default, "6 1/2''","Bottom"]
                    list = ["", "", "4 1/2''|6 1/2''","Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP Eave Wall")
                    if not(input == false)
                        case input[2]
                            when "4 1/2''"
                                input[2] = 4.5
                            when "6 1/2''"
                                input[2] = 6.5
                            when "8 1/4''"
                                input[2] = 8.25
                            else
                                input[2] = 10.25
                        end # case
                        # prompt changes defaults slightly - adjust if necessary
                        diff_height = wall_height_default - input[1]
                        if diff_height.abs < 0.0625
                            input[1] = wall_height_default
                        end # if
                        diff_length = wall_length_default - input[0]
                        if diff_length.abs < 0.0625
                            input[0] = wall_length_default
                        end # if
                    end # if
                    return input
                end # wall_prompt
                #------------------------------------------------------
                def self.gable_wall_prompt(wall_length_default,wall_height_default)
                    # setup dialog box
                    prompts = ["Wall Length (inches):","Short Shoulder Height (inches):","Roof Pitch (rise in inches):","Wall Thinckness:","Side of House:","Direction of Rake:","Post @ Left","Post @ Right"]
                    defaults = [wall_length_default,wall_height_default,6.0,"6 1/2''","Right","Right","No","No"]
                    list = ["", "","","4 1/2''|6 1/2''","Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest","Left|Right","No|Yes","No|Yes"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP Gable Wall")
                    
                    if not(input == false)
                        # set thichness based on user selection in dialog
                        case input[3]
                            when "4 1/2''"
                            input[3] = 4.5
                            when "6 1/2''"
                            input[3] = 6.5
                            when "8 1/4''"
                            input[3] = 8.25
                            else
                            input[3] = 10.25
                        end # case

                        # prompt changes defaults slightly - adjust if necessary
                        diff_height = wall_height_default - input[1]
                        if diff_height.abs < 0.0625
                            input[1] = wall_height_default
                        end # if
                        diff_length = wall_length_default - input[0]
                        if diff_length.abs < 0.0625
                            input[0] = wall_length_default
                        end # if
                    end # if
                    return input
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
                        return input = []
                    end # if
                end # what_type_of_wall_prompt
                #------------------------------------------------------
                def self.gable_roof_prompt
                    prompts = ["Roof Thickness:","Eave Overhang (inches):","Right Rake Overhang (inches)","Left Rake Overhang (inches)","Plumb Cut Overhang:","Orientation of Panels:"]
                    defaults = ["8 1/4''",0.0,0.0,0.0,"No","Vertical"]
                    list = ["6 1/2''|8 1/4''|10 1/4''|12 1/4''","","","","No|Yes","Vertical|Horizontal"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP roof")
                    
                    case input[0]
                        when "4 1/2''"
                            input[0] = 4.5
                        when "6 1/2''"
                            input[0] = 6.5
                        when "8 1/4''"
                            input[0] = 8.25
                        when "10 1/4''"
                            input[0] = 10.25
                        else
                            input[0] = 12.25
                    end # case

                    return input
                end # gable_roof_prompt
                #------------------------------------------------------
                def self.new_roof_dialog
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

                        if input == false
                            puts("Process canceled by user!")
                        else                       
                            thickness = input[0]
                            eave_overhang = input[1]
                            right_rake_overhang = input[2]
                            left_rake_overhang = input[3]
                            if input[4] == "No"
                                eave_style = SQUARE_CUT
                            else
                                eave_style = PLUMB_CUT
                            end # if
                            orientation = input[5]
                            
                            # add roof
                            SIP_builder.draw_gable_roof(selection,thickness,eave_overhang,right_rake_overhang,left_rake_overhang,eave_style,orientation) 
                        end # if
                    else
                        UI.messagebox("ERROR MESSAGE#{self}: PLEASE CHOOSE A SINGLE FACE TO CREATE A NEW ROOF")
                    end # if
                end # new_roof_dialog
                #------------------------------------------------------
                def self.new_beam_prompt(beam_length_default)
                    if not(beam_length_default.nil?)
                        beam_length_default = beam_length_default.to_f
                        prompts = ["Beam Width (inches):","Beam Depth (inches):","Post @ Right:","Post @ Left:","Beam Length (inches):"]
                        defaults = ["5 1/2''","24''","Yes","Yes",beam_length_default.inch]
                        list = ["3 1/2''|5 1/2''","11 7/8''|14''|15''|16''|18''|21''|22 1/2''|24''","Yes|No","No|Yes",""]
                        input = UI.inputbox(prompts, defaults, list, "Insert Glulam Beam")
                        
                        case input[0]
                            when "3 1/2''"
                                input[0] = 3.5
                            when "5 1/2''"
                                input[0] = 5.5
                            else
                                input[0] = nil
                        end # case
                        case input[1]
                            when "11 7/8''"
                                input[1] = 11.875
                            when "14''"
                                input[1] = 14.0
                            when "15''"
                                input[1] = 15.0
                            when "16''"
                                input[1] = 16.0
                            when "18''"
                                input[1] = 18.0
                            when "21''"
                                input[1] = 21.0
                            when "22 1/2''"
                                input[1] = 22.5
                            else
                                input[1] = 24.0
                        end # case
                        return input
                    else
                        return nil
                    end #if     
                end # new_beam_prompt
                #------------------------------------------------------
                def self.new_beam_dialog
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
                        if input == false
                            puts("Process canceled by user!")
                        else
                            beam_width = input[0]
                            beam_depth = input[1]
                            post_on_right = input[2]
                            post_on_left = input[3]
                            beam_length = input[4]

                            closest_end_of_beam_line = rake_point.project_to_line(beam_line)

                            #create offset eave based on rake_point parallel to ridge
                            new_line_x_offset = closest_end_of_beam_line.x - rake_point.x
                            new_line_y_offset = closest_end_of_beam_line.y - rake_point.y

                            angle_in_radians = Math::atan(new_line_x_offset/new_line_y_offset)
                            angle_in_degrees = angle_in_radians.radians
                            puts("First angle: #{angle_in_degrees}")
              
                            new_line = []                   
                            new_line[0] = Geom::Point3d.new([rake_point.x,rake_point.y,rake_point.z])
                            new_line[1] = Geom::Point3d.new([rake_point.x+new_line_x_offset,rake_point.y+new_line_y_offset,rake_point.z])
        
                            quadrant = SIP_tools.roof_quadrant(new_line,beam_line)
                            rotation_angle_in_degrees = SIP_tools.beam_rotate_angle(quadrant,angle_in_degrees)

                            insert_point = SIP_tools.beam_insert_point(beam_line,rake_point,pitch,beam_depth,beam_width,beam_height,quadrant)

                            post_height = beam_height-beam_depth-(beam_height-(insert_point.z+beam_depth))

                            SIP_tools.start_undo("Add Glulam Beam",true)
                            SIP_builder.insert_roof_object(SIP_glulam,"ridge beam",beam_length,beam_depth,beam_width,insert_point.x,insert_point.y,insert_point.z,0,0,rotation_angle_in_degrees,model.active_entities)

                            move_length_closet_post = beam_width+SKIN_THICKNESS # hypot
                            offset_closet_post = SIP_tools.post_offset_on_beam(quadrant,move_length_closet_post,angle_in_degrees)

                            move_length_furthest_post = beam_length-SKIN_THICKNESS # hypot
                            offset_furthest_post = SIP_tools.post_offset_on_beam(quadrant,move_length_furthest_post,angle_in_degrees)

                            if post_on_right == "Yes"
                                SIP_builder.insert_roof_object(SIP_post,"Beam Post",post_height,beam_width,beam_width,insert_point.x+offset_closet_post[0],insert_point.y+offset_closet_post[1],insert_point.z-post_height,0,270,rotation_angle_in_degrees,model.active_entities)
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
                    selections = SIP_tools.get_selection
                    wall_line = SIP_tools.wall_line_selection(selections)
                    # If an edge is selected, draw a wall 
                    if not(wall_line.nil?)
                        wall_length = SIP_tools.distance_2pts(wall_line[0],wall_line[1])
                        if selections.count == 1
                            wall_height = 120.0
                        else
                            wall_height = SIP_tools.find_selected_height(selections)
                            if wall_height.nil?
                                wall_height = 120.0
                            end # if
                        end # if

                        puts("Wall Length: #{wall_length}")
                        puts("Wall Height: #{wall_height}")

                        input = self.eave_wall_prompt(wall_length,wall_height)
                        if input == false
                            puts("Process canceled by user!")
                        else
                            wall_length = input[0]
                            wall_height = input[1]
                            wall_thickness = input[2]
                            side_of_house = input[3]
                            SIP_builder.draw_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_line)
                        end # if             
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
                            puts("Default Height")
                            wall_height = 120.0
                        else
                            puts("Selection Count: #{selections.count}")
                            wall_height = SIP_tools.find_selected_height(selections)
                            if wall_height.nil?
                                wall_height = 120.0
                            end # if
                        end # if

                        puts("Wall Length: #{wall_length}")
                        puts("Wall Height: #{wall_height}")

                        input = self.gable_wall_prompt(wall_length,wall_height)
                        if input == false
                            puts("Process canceled by user!")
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
                    test = SIP_carpenter.bevel_object

                end # test_dialog
            end # SIP_designer
        end # SIP_structures
    end # Extensions
end # Sketchup
