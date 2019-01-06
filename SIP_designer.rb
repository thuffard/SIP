require 'sketchup.rb'
require 'SIPnew/SIP_object.rb'
require 'SIPnew/wall.rb'
require 'SIPnew/gable.rb'
require 'SIPnew/panel.rb'
require 'SIPnew/2x.rb'
require 'SIPnew/bs.rb'
require 'SIPnew/SIP_tools.rb'
require 'SIPnew/SIP_builder.rb'
require 'SIPnew/SIP_reload.rb'
#require 'SIPnew/SIP_panel.rb'
#require 'SIPnew/SIP_2x.rb'
#require 'SIPnew/SIP_bs.rb'

module Sketchup
    module Extensions
        module SIP_structures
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
                    defaults = [wall_length_default,wall_height_default,6.0,"6 1/2''","SouthEast","Right","No","No"]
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
                end # if
                #------------------------------------------------------
                def self.test_dialog
                    selections = SIP_tools.get_selection
                    wall_line = self.wall_line_selection(selections)
                    
                    # If an edge is selected, draw a wall 
                    if wall_edge.is_a?(Sketchup::Edge)
                        wall_length = SIP_tools.distance_2pts(wall_line[0],wall_line[1])
                        
                        input = self.eave_wall_prompt(wall_length)
                        if input == false
                            puts("Process canceled by user!")
                        else
                            wall_length = input[0]
                            wall_height = input[1]
                            wall_thickness = input[2]
                            side_of_house = input[3]
                            
                            wall_line = SIP_tools.points(input[3],wall_line)
                            insertion_point = wall_line[0]

                            # start an undo-able session
                            SIP_tools.start_undo("Add Wall",false)
                            puts(side_of_house)
                            # add wall
                            wall = SIP_wall.new(type:"Eave Wall",definition:"Wall",layer:"2 - Building Element - Walls")                        
                            wall.add_faces(wall_length,wall_height,wall_thickness)
                            wall.add_bottom_plate!
                            wall.add_top_plate!
                            wall.add_end_cap_right!
                            wall.add_end_cap_left!
                            wall.fill_with_panels!

                            # end an undo-able session
                            SIP_tools.stop_undo
                        end # if
                    end # if
                end # new_dialog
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
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup
