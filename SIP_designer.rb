module TLH_Structures_LLC
    module SIP_structures
        # SIP_designer is responsible for interacting with the user and coordinating with the SIP_builder module
        module SIP_designer

            # ── Private helpers ─────────────────────────────────────────────────────────
            # Ensure model defaults have been set; show the model prompt if not.
            def self.ensure_model_set(model)
                unless model.get_attribute(SIP_DICTIONARY, MODEL_SET, false)
                    SIP_draftsman.model_prompt
                end
            end

            # Return [prompt_list, display_string] for SIP wall thickness.
            def self.wall_thickness_list(model)
                default = model.get_attribute(SIP_DICTIONARY, WALL_THICKNESS, 6.5)
                list = SIP_prompt_list.new(constant_array: AVAILABLE_WALL_THICKNESSES)
                [list, list.text(default)]
            end

            # Return [prompt_list, display_string] for stick-frame wall thickness.
            def self.stick_wall_thickness_list(model)
                default = model.get_attribute(SIP_DICTIONARY, STICK_WALL_THICKNESS, 5.5)
                list = SIP_prompt_list.new(constant_array: AVAILABLE_STICK_WALL_THICKNESSES)
                [list, list.text(default)]
            end

            # Return [prompt_list, display_string] for roof thickness.
            def self.roof_thickness_list(model)
                default = model.get_attribute(SIP_DICTIONARY, ROOF_THICKNESS, 10.25)
                list = SIP_prompt_list.new(constant_array: AVAILABLE_ROOF_THICKNESSES)
                [list, list.text(default)]
            end

            # Return [prompt_list, display_string] for floor thickness.
            def self.floor_thickness_list(model)
                default = model.get_attribute(SIP_DICTIONARY, FLOOR_THICKNESS, 6.5)
                list = SIP_prompt_list.new(constant_array: AVAILABLE_FLOOR_THICKNESSES)
                [list, list.text(default)]
            end

            # Snap value back to default when within the 1/16" rounding tolerance.
            def self.snap(value, default, tolerance = 0.0625)
                (default - value).abs < tolerance ? default : value
            end

            # Derive wall line, length, and height from the current edge selection.
            # Returns [wall_line, wall_length, wall_height], or nil if no wall line found.
            def self.wall_selection_dimensions(selections)
                wall_line = SIP_tools.wall_line_selection(selections)
                return nil if wall_line.nil?
                wall_length = SIP_tools.distance_2pts(wall_line[0], wall_line[1])
                wall_height = if selections.count == 1
                    120.0
                else
                    SIP_tools.find_selected_height(selections) || 120.0
                end
                puts("Wall Length: #{wall_length}") if DEBUG
                puts("Wall Height: #{wall_height}") if DEBUG
                [wall_line, wall_length, wall_height]
            end
            # ── End private helpers ──────────────────────────────────────────────────────

            #------------------------------------------------------
            def self.gable_structure_prompt(length_default, width_default, height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = wall_thickness_list(model)
                default_pitch = model.get_attribute(SIP_DICTIONARY, ROOF_PITCH, 6.0)

                prompts  = ["Length (inches):", "Width (inches):", "Height (inches):", "Wall Thickness:", "Pitch:"]
                defaults = [length_default.inch, width_default.inch, height_default.inch, t_str, default_pitch]
                list     = ["", "", "", t_list.prompt, ""]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[3] = t_list.convert_from_string(input[3])
                input[0] = snap(input[0], length_default)
                input[1] = snap(input[1], width_default)
                input[2] = snap(input[2], height_default)
                input
            end # gable_structure_prompt

            #------------------------------------------------------
            def self.box_structure_prompt(length_default, width_default, height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = wall_thickness_list(model)

                prompts  = ["Length (inches):", "Width (inches):", "Height (inches):", "Wall Thickness:"]
                defaults = [length_default.inch, width_default.inch, height_default.inch, t_str]
                list     = ["", "", "", t_list.prompt]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[3] = t_list.convert_from_string(input[3])
                input[0] = snap(input[0], length_default)
                input[1] = snap(input[1], width_default)
                input[2] = snap(input[2], height_default)
                input
            end # box_structure_prompt

            #------------------------------------------------------
            def self.complex_wall_prompt
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = wall_thickness_list(model)

                prompts  = ["Wall Thickness:", "Side of House:"]
                defaults = [t_str, "Bottom"]
                list     = [t_list.prompt, "Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest"]
                input    = SIP_ui.inputbox(prompts, defaults, list, "Insert SIP Complex Wall")
                return nil if input == false

                input[0] = t_list.convert_from_string(input[0])
                input
            end # complex_wall_prompt

            #------------------------------------------------------
            def self.pitch_prompt
                model = Sketchup.active_model
                ensure_model_set(model)

                roof_pitch = model.get_attribute(SIP_DICTIONARY, ROOF_PITCH, 6.0)
                input = SIP_ui.inputbox(["Pitch of Attached Roof (inches):"], [roof_pitch], [""], "Pitch")
                return nil if input == false || input[0] == 0
                input
            end # pitch_prompt

            #------------------------------------------------------
            def self.eave_wall_prompt(wall_length_default, wall_height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = wall_thickness_list(model)

                prompts  = ["Wall Length (inches):", "Wall Height (inches):", "Wall Thickness:", "Side of House:", "Standard Panel Width:"]
                defaults = [wall_length_default.inch, wall_height_default.inch, t_str, "Bottom", "8ft"]
                list     = ["", "", t_list.prompt, "Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest", "4ft|8ft"]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[2] = t_list.convert_from_string(input[2])
                input[0] = snap(input[0], wall_length_default)
                input[1] = snap(input[1], wall_height_default)
                input
            end # eave_wall_prompt

            #------------------------------------------------------
            def self.gable_wall_prompt(wall_length_default, wall_height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = wall_thickness_list(model)
                default_pitch = model.get_attribute(SIP_DICTIONARY, ROOF_PITCH, 6.0)

                prompts  = ["Wall Length (inches):", "Short Shoulder Height (inches):", "Roof Pitch (rise in inches):", "Wall Thickness:", "Side of House:", "Direction of Rake:", "Post @ Left", "Post @ Right"]
                defaults = [wall_length_default.inch, wall_height_default.inch, default_pitch.inch, t_str, "Right", "Right", "No", "No"]
                list     = ["", "", "", t_list.prompt, "Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest", "Left|Right", "No|Yes", "No|Yes"]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[3] = t_list.convert_from_string(input[3])
                input[0] = snap(input[0], wall_length_default)
                input[1] = snap(input[1], wall_height_default)
                input
            end # gable_wall_prompt

            #------------------------------------------------------
            def self.stick_gable_wall_prompt(wall_length_default, wall_height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = stick_wall_thickness_list(model)
                default_pitch = model.get_attribute(SIP_DICTIONARY, ROOF_PITCH, 6.0)

                prompts  = ["Wall Length (inches):", "Short Shoulder Height (inches):", "Roof Pitch (rise in inches):", "Wall Thickness:", "Side of House:", "Direction of Rake:", "Post @ Left", "Post @ Right"]
                defaults = [wall_length_default.inch, wall_height_default.inch, default_pitch.inch, t_str, "Right", "Right", "No", "No"]
                list     = ["", "", "", t_list.prompt, "Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest", "Left|Right", "No|Yes", "No|Yes"]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[3] = t_list.convert_from_string(input[3])
                input[0] = snap(input[0], wall_length_default)
                input[1] = snap(input[1], wall_height_default)
                input
            end # stick_gable_wall_prompt

            #------------------------------------------------------
            def self.stick_wall_prompt(wall_length_default, wall_height_default, title)
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = stick_wall_thickness_list(model)

                prompts  = ["Wall Length (inches):", "Wall Height (inches):", "Wall Thickness:", "Side of House:"]
                defaults = [wall_length_default.inch, wall_height_default.inch, t_str, "Bottom"]
                list     = ["", "", t_list.prompt, "Left|Right|Top|Bottom|NorthWest|NorthEast|SouthEast|SouthWest"]
                input    = SIP_ui.inputbox(prompts, defaults, list, title)
                return nil if input == false

                input[2] = t_list.convert_from_string(input[2])
                input[0] = snap(input[0], wall_length_default)
                input[1] = snap(input[1], wall_height_default)
                input
            end # stick_wall_prompt

            #------------------------------------------------------
            def self.what_type_of_wall_prompt
                input = SIP_ui.inputbox(["What type of wall:"], ["Eave Wall"], ["Eave Wall|Gable Wall|Special Wall"], "Type of Wall")
                input == false ? nil : input
            end # what_type_of_wall_prompt

            #------------------------------------------------------
            def self.gable_roof_prompt
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = roof_thickness_list(model)

                eave_overhang_default       = model.get_attribute(SIP_DICTIONARY, EAVE_OVERHANG, 12.0)
                eave_style_default          = model.get_attribute(SIP_DICTIONARY, EAVE_STYLE, SQUARE_CUT) == SQUARE_CUT ? "No" : "Yes"
                ridge_overhang_default      = model.get_attribute(SIP_DICTIONARY, RIDGE_OVERHANG, 0.0)
                ridge_style_default         = model.get_attribute(SIP_DICTIONARY, RIDGE_STYLE, PLUMB_CUT) == SQUARE_CUT ? "No" : "Yes"
                left_rake_overhang_default  = model.get_attribute(SIP_DICTIONARY, LEFT_RAKE_OVERHANG, 12.0)
                right_rake_overhang_default = model.get_attribute(SIP_DICTIONARY, RIGHT_RAKE_OVERHANG, 12.0)

                prompts  = ["Roof Thickness:", "Right Rake Overhang (inches)", "Left Rake Overhang (inches)", "Eave Overhang (inches):", "Plumb Cut Eave:", "Ridge Overhang (inches):", "Plumb Cut Ridge:", "Orientation of Panels:", "Standard Panel Width:"]
                defaults = [t_str, right_rake_overhang_default.inch, left_rake_overhang_default.inch, eave_overhang_default.inch, eave_style_default, ridge_overhang_default.inch, ridge_style_default, "Vertical", "8ft"]
                list     = [t_list.prompt, "", "", "", "No|Yes", "", "No|Yes", "Vertical|Horizontal", "8ft|4ft"]
                input    = SIP_ui.inputbox(prompts, defaults, list, "Insert SIP Roof")
                return nil if input == false

                input[0] = t_list.convert_from_string(input[0])
                input[4] = input[4] == "Yes" ? PLUMB_CUT : SQUARE_CUT
                input[6] = input[6] == "Yes" ? PLUMB_CUT : SQUARE_CUT
                input
            end # gable_roof_prompt

            #------------------------------------------------------
            def self.floor_prompt
                model = Sketchup.active_model
                ensure_model_set(model)

                t_list, t_str = floor_thickness_list(model)

                prompts  = ["Floor Thickness:", "Orientation of Panels:"]
                defaults = [t_str, "Vertical"]
                list     = [t_list.prompt, "Vertical|Horizontal"]
                input    = SIP_ui.inputbox(prompts, defaults, list, "Insert SIP Floor")
                return nil if input == false

                input[0] = t_list.convert_from_string(input[0])
                input
            end # floor_prompt

            #------------------------------------------------------
            def self.new_beam_prompt(beam_length_default)
                return nil if beam_length_default.nil?

                model = Sketchup.active_model
                ensure_model_set(model)

                beam_thickness_list    = SIP_prompt_list.new(constant_array: AVAILABLE_BEAM_THICKNESSES)
                beam_depth_list        = SIP_prompt_list.new(constant_array: AVAILABLE_BEAM_DEPTHS)
                beam_depth_default_str = beam_depth_list.text(model.get_attribute(SIP_DICTIONARY, STANDARD_BEAM_DEPTH, 24))

                beam_length_default = beam_length_default.to_f
                prompts  = ["Beam Width (inches):", "Beam Depth (inches):", "Post @ Right:", "Post @ Left:", "Beam Length (inches):"]
                defaults = ["5 1/2''", beam_depth_default_str, "Yes", "Yes", beam_length_default.inch]
                list     = [beam_thickness_list.prompt, beam_depth_list.prompt, "Yes|No", "No|Yes", ""]
                input    = SIP_ui.inputbox(prompts, defaults, list, "Insert Glulam Beam")
                return nil if input == false

                input[0] = beam_thickness_list.convert_from_string(input[0])
                input[1] = beam_depth_list.convert_from_string(input[1])
                input
            end # new_beam_prompt

            #------------------------------------------------------
            def self.new_solid_core_eave_wall_dialog
                SKETCHUP_CONSOLE.clear
                selections = SIP_tools.get_selection
                selections = selections.select { |entity| entity.is_a?(Sketchup::Edge) }
                if selections.count > 0
                    dims = wall_selection_dimensions(selections)
                    if dims
                        wall_line, wall_length, wall_height = dims
                        puts("Found wall line!") if DEBUG
                        input = self.eave_wall_prompt(wall_length, wall_height, "Insert Solid Core Eave Wall")
                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else
                            SIP_builder.draw_solid_core_eave_wall(input[3], input[0], input[1], input[2], wall_line)
                        end
                    end
                else
                    SIP_ui.error("Please select a wall line and a height line (height line is optional)")
                end
            end # new_solid_core_eave_wall_dialog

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
                    if normal[2] < 0
                        selection.reverse!
                        SIP_ui.error("Expecting front-facing-up roof faces. Reversing face.")
                    end # if

                    # create a prompt to gather info from user about the new roof
                    input = self.gable_roof_prompt

                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        thickness           = input[0]
                        right_rake_overhang = input[1]
                        left_rake_overhang  = input[2]
                        eave_overhang       = input[3]
                        eave_style          = input[4]
                        ridge_overhang      = input[5]
                        ridge_style         = input[6]
                        orientation         = input[7]
                        default_panel_width = input[8]

                        if DEBUG
                            puts("Selection: #{selection}")
                            puts("Right Overhang: #{right_rake_overhang}")
                            puts("Left Overhang: #{left_rake_overhang}")
                            puts("Eave Overhang: #{eave_overhang}")
                            puts("Eave Style: #{eave_style}")
                            puts("Ridge Overhang: #{ridge_overhang}")
                            puts("Ridge Style: #{ridge_style}")
                            puts("Orientation: #{orientation}")
                        end # if

                        # add roof
                        SIP_builder.draw_gable_roof(selection, thickness, right_rake_overhang, left_rake_overhang, eave_overhang, eave_style, ridge_overhang, ridge_style, orientation, default_panel_width)
                    end # if
                else
                    SIP_ui.error("Please choose a single face to create a new roof.")
                end # if
            end # new_roof_dialog

            #------------------------------------------------------
            def self.new_floor_dialog
                SKETCHUP_CONSOLE.clear
                model = Sketchup.active_model
                entities = model.active_entities
                selections = SIP_tools.get_selection

                edges = selections.select {|entity| entity.is_a?(Sketchup::Edge)}

                if edges.count >= 2
                    lines = []
                    array_of_points_on_line = []
                    points = []
                    line_count = 0
                    array_count = 0
                    point_count = 0

                    edges.each {|line_edge|
                        lines[line_count] = line_edge.line
                        point_count = 0
                        edges.each {|edge|
                            if edge.start.position.on_line?(lines[line_count]) && edge.end.position.on_line?(lines[line_count])
                                points[point_count] = SIP_tools.point_to_array(edge.start.position)
                                points[point_count+1] = SIP_tools.point_to_array(edge.end.position)
                                point_count += 2
                            end # if
                        } # each
                        points = SIP_tools.sort_by_index(points,false,0,1,2)
                        points.uniq!
                        array_of_points_on_line[array_count] = points
                        points = []
                        line_count += 1
                        array_count += 1
                    } # each
                    array_of_points_on_line.uniq!
                    # if there are two floor edges
                    if array_of_points_on_line.count == 2
                        line1 = [array_of_points_on_line[0].first,array_of_points_on_line[0].last]
                        line1 = SIP_tools.sort_by_index(line1,false,0,1,2)
                        line2 = [array_of_points_on_line[1].first,array_of_points_on_line[1].last]
                        line2 = SIP_tools.sort_by_index(line2,false,0,1,2)
                        count = 0
                        puts("Line1:")
                        line1.each {|point|
                            puts("[#{count}](#{point.x.inch},#{point.y.inch},#{point.z.inch})")
                            count += 1
                        } # each
                        count = 0
                        puts("Line2:")
                        line2.each {|point|
                            puts("[#{count}](#{point.x.inch},#{point.y.inch},#{point.z.inch})")
                            count += 1
                        } # each
                        floor_points = []
                        puts("firsts #{line1.first == line2.first} - last #{line1.last == line2.last} - first=last #{line1.first == line2.last} - last=first #{line1.last == line2.first}")
                        if (line1.last == line2.first) && (line1.first.x < line2.first.x) && (line1.first.y < line1.last.y)
                            puts("FOUND CASE 1")
                            floor_points[0] = line1.first
                            floor_points[1] = line1.last
                            floor_points[2] = line2.last
                            floor_points[3] = [line1.first.x+SIP_tools.x_distance_2pts(line2.first,line2.last),line1.first.y+SIP_tools.y_distance_2pts(line2.first,line2.last),line1.first.z]
                        elsif (line1.first == line2.last) && (line1.first.x > line2.first.x) && (line2.first.y < line2.last.y)
                            puts("FOUND CASE 2")
                            floor_points[0] = line2.first
                            floor_points[1] = line2.last
                            floor_points[2] = line1.last
                            floor_points[3] = [line2.first.x+SIP_tools.x_distance_2pts(line1.first,line1.last),line2.first.y+SIP_tools.y_distance_2pts(line1.first,line1.last),line1.first.z]
                        elsif (line1.last == line2.first) && (line1.first.x < line2.first.x) && (line1.first.y > line1.last.y)
                            puts("FOUND CASE 3")
                            floor_points[0] = line1.first
                            floor_points[1] = [line1.first.x+SIP_tools.x_distance_2pts(line2.first,line2.last),line1.first.y+SIP_tools.y_distance_2pts(line2.first,line2.last),line1.first.z]
                            floor_points[2] = line2.last
                            floor_points[3] = line1.last
                        elsif  (line1.first == line2.last) && (line1.first.x > line2.first.x) && (line2.first.y > line2.last.y)
                            puts("FOUND CASE 4")
                            floor_points[0] = line2.first
                            floor_points[1] = [line2.first.x+SIP_tools.x_distance_2pts(line1.first,line1.last),line2.first.y+SIP_tools.y_distance_2pts(line1.first,line1.last),line1.first.z]
                            floor_points[2] = line1.last
                            floor_points[3] = line2.last
                        elsif (line1.last == line2.last) && (line1.first.y < line2.first.y) && (line1.first.y < line1.last.y)
                            puts("FOUND CASE 5")
                            floor_points[0] = [line1.first.x-SIP_tools.x_distance_2pts(line2.first,line2.last),line1.first.y+SIP_tools.y_distance_2pts(line2.first,line2.last),line1.first.z]
                            floor_points[1] = line2.first
                            floor_points[2] = line1.last
                            floor_points[3] = line1.first
                        elsif (line1.last == line2.last) && (line1.first.y > line2.first.y) &&(line1.first.y > line1.last.y)
                            puts("FOUND CASE 6")
                            floor_points[0] = [line2.first.x-SIP_tools.x_distance_2pts(line1.first,line1.last),line2.first.y+SIP_tools.y_distance_2pts(line1.first,line1.last),line1.first.z]
                            floor_points[1] = line1.first
                            floor_points[2] = line1.last
                            floor_points[3] = line2.first
                        elsif (line1.first == line2.first) && (line1.last.y < line2.last.y) && (line1.first.y > line1.last.y)
                            puts("FOUND CASE 7")
                            floor_points[0] = line1.first
                            floor_points[1] = line2.last
                            floor_points[2] = [line2.last.x+SIP_tools.x_distance_2pts(line1.first,line1.last),line2.last.y-SIP_tools.y_distance_2pts(line1.first,line1.last),line1.first.z]
                            floor_points[3] = line1.last
                        elsif (line1.first == line2.first) && (line1.last.y > line2.last.y) && (line1.first.y < line1.last.y)
                            puts("FOUND CASE 8")
                            floor_points[0] = line1.first
                            floor_points[1] = line1.last
                            floor_points[2] = [line1.last.x+SIP_tools.x_distance_2pts(line2.first,line2.last),line1.last.y-SIP_tools.y_distance_2pts(line2.first,line2.last),line1.first.z]
                            floor_points[3] = line2.last
                        elsif (line1.first == line2.last) && (line1.first.x == line1.last.x)
                            puts("FOUND CASE 9")
                            floor_points[0] = line2.first
                            floor_points[1] = [line2.first.x,line1.last.y,line1.first.z]
                            floor_points[2] = line1.last
                            floor_points[3] = line1.first
                        elsif (line1.last == line2.first) && (line2.first.x == line2.last.x)
                            puts("FOUND CASE 10")
                            floor_points[0] = line1.first
                            floor_points[1] = line1.last
                            floor_points[2] = line2.last
                            floor_points[3] = [line1.first.x,line2.last.y,line1.first.z]
                        elsif (line1.first == line2.last) && (line2.first.x == line2.last.x)
                            puts("FOUND CASE 11")
                            floor_points[0] = line2.first
                            floor_points[1] = line1.first
                            floor_points[2] = line1.last
                            floor_points[3] = [line1.last.x,line2.first.y,line1.first.z]
                        elsif (line1.last == line2.first) && (line1.first.x == line1.last.x)
                            puts("FOUND CASE 12")
                            floor_points[0] = line1.first
                            floor_points[1] = line1.last
                            floor_points[2] = line2.last
                            floor_points[3] = [line2.last.x,line1.first.y,line1.first.z]
                        elsif (line1.first == line2.first) && (line2.first.x == line2.last.x)
                            puts("FOUND CASE 13")
                            floor_points[0] = line1.first
                            floor_points[1] = line2.last
                            floor_points[2] = [line1.last.x,line2.last.y,line1.first.z]
                            floor_points[3] = line1.last
                        elsif (line1.last == line2.last) && (line2.first.x == line2.last.x)
                            puts("FOUND CASE 14")
                            floor_points[0] = [line1.first.x,line2.first.y,line1.first.z]
                            floor_points[1] = line1.first
                            floor_points[2] = line1.last
                            floor_points[3] = line2.first
                        else
                            puts("LOST#{self}:firsts #{line1.first == line2.first} - last #{line1.last == line2.last} - first=last #{line1.first == line2.last} - last=first #{line1.last == line2.first}")
                        end #if

                        if floor_points.count != 4
                            SIP_ui.error("Could not determine floor corners from the selected edges. Please select exactly two adjacent floor edges.")
                        else

                        count = 0
                        puts("Floor Points:")
                        floor_points.each {|point|
                            puts("[#{count}](#{point.x.inch},#{point.y.inch},#{point.z.inch})")
                            count += 1
                        } # each

                        # create a prompt to gather info from user about the new floor
                        input = self.floor_prompt

                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else
                            thickness = input[0]
                            orientation = input[1]

                            # add floor
                            SIP_builder.draw_floor(floor_points,thickness,orientation)
                        end # if input
                        end # if floor_points.count == 4
                    else
                        SIP_ui.error("Please choose edges on only two sides of a floor. #{array_of_points_on_line.count} sides were found. Each side must meet at a common corner.")
                    end # if
                else
                    SIP_ui.error("Please choose the edges on two sides of a floor. Only one was found. Each side must meet at a common corner.")
                end # if
            end # new_floor_dialog

            #------------------------------------------------------
            def self.new_beam_dialog
                SKETCHUP_CONSOLE.clear
                model = Sketchup.active_model
                entities = model.active_entities
                selections = SIP_tools.get_selection
                beam_line = SIP_tools.beam_line_selection(selections)
                rake_point = SIP_tools.lowest_selected_point(selections)
                # If beam line and a rake point are selected, draw a beam with optional posts
                if (not(beam_line.nil?) && not(rake_point.nil?))
                    beam_length = SIP_tools.distance_2pts(beam_line[0],beam_line[1])
                    pitch = SIP_tools.find_selected_pitch(selections,beam_line)
                    beam_height = beam_line[0].z

                    input = self.new_beam_prompt(beam_length)
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        beam_width   = input[0]
                        beam_depth   = input[1]
                        post_on_right = input[2]
                        post_on_left  = input[3]
                        beam_length  = input[4]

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
                        SIP_builder.insert_roof_object(SIP_glulam,"Glulam",beam_length,beam_depth,beam_width,insert_point.x,insert_point.y,insert_point.z,0,0,rotation_angle_in_degrees,model.active_entities)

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
                    SIP_ui.error("Please choose a beam line and an edge on the rake below the beam line.")
                end #if
            end # new_beam_dialog

            #------------------------------------------------------
            def self.new_complex_wall_dialog
                SKETCHUP_CONSOLE.clear
                selections = SIP_tools.get_selection
                selections = selections.select {|entity| entity.is_a?(Sketchup::Face)}
                if selections.count == 1
                    face = selections.first
                    # If a face is selected, draw a complex wall
                    input = self.complex_wall_prompt
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        wall_thickness = input[0]
                        side_of_house  = input[1]
                        SIP_builder.draw_complex_wall(side_of_house, wall_thickness, face)
                    end # if
                else
                    SIP_ui.error("Please select a wall face.")
                end # if
            end # new_complex_wall_dialog

            #------------------------------------------------------
            def self.new_eave_wall_dialog
                SKETCHUP_CONSOLE.clear
                selections = SIP_tools.get_selection
                selections = selections.select { |entity| entity.is_a?(Sketchup::Edge) }
                if selections.count > 0
                    dims = wall_selection_dimensions(selections)
                    if dims
                        wall_line, wall_length, wall_height = dims
                        puts("Found wall line!") if DEBUG
                        input = self.eave_wall_prompt(wall_length, wall_height, "Insert SIP Eave Wall")
                        if input.nil?
                            puts("Process canceled by user!") if DEBUG
                        else
                            SIP_builder.draw_eave_wall(input[3], input[0], input[1], input[2], wall_line, input[4])
                        end # if
                    end # if
                else
                    SIP_ui.error("Please select a wall line and a height line (height line is optional)")
                end # if
            end # new_eave_wall_dialog

            #------------------------------------------------------
            def self.new_solid_core_gable_wall_dialog
                selections = SIP_tools.get_selection
                dims = wall_selection_dimensions(selections)
                if dims
                    wall_line, wall_length, wall_height = dims
                    input = self.gable_wall_prompt(wall_length, wall_height, "Insert Solid Core Gable Wall")
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        SIP_builder.draw_solid_core_gable_wall(input[4], input[0], input[1], input[3], wall_line, input[2], input[5], input[6], input[7])
                    end # if
                end # if
            end # new_solid_core_gable_wall_dialog

            #------------------------------------------------------
            def self.new_gable_wall_dialog
                selections = SIP_tools.get_selection
                dims = wall_selection_dimensions(selections)
                if dims
                    wall_line, wall_length, wall_height = dims
                    input = self.gable_wall_prompt(wall_length, wall_height, "Insert SIP Gable Wall")
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        SIP_builder.draw_gable_wall(input[4], input[0], input[1], input[3], wall_line, input[2], input[5], input[6], input[7])
                    end # if
                end # if
            end # new_gable_wall_dialog

            #------------------------------------------------------
            # Whole gable wall from one selected face (both rakes in one wall; see SIP_builder.draw_gable_wall_from_face)
            def self.new_whole_gable_wall_dialog
                SKETCHUP_CONSOLE.clear
                faces = SIP_tools.get_selection.grep(Sketchup::Face)
                unless faces.count == 1
                    SIP_ui.error("Please select one gable wall face (the outside face of the wall).")
                    return
                end # unless
                face = faces.first
                model = Sketchup.active_model
                ensure_model_set(model)
                t_list, t_str = wall_thickness_list(model)
                prompts  = ["Wall Thickness:", "Outside of the Wall Is the Face's:", "Standard Panel Width:", "Lay Panels (seen from outside):", "Post @ Left", "Post @ Right"]
                defaults = [t_str, "Front", "8ft", "Left", "No", "No"]
                list     = [t_list.prompt, "Front|Back", "4ft|8ft", "Left|Right|Joint at apex|Centred on apex", "No|Yes", "No|Yes"]
                input    = SIP_ui.inputbox(prompts, defaults, list, "Insert SIP Whole Gable Wall")
                return if input == false
                begin
                    wall = SIP_builder.draw_gable_wall_from_face(face, t_list.convert_from_string(input[0]),
                        exterior_side: input[1], panel_width: input[2], layout: input[3], post_left: input[4], post_right: input[5])
                    SIP_ui.error(wall.warnings.join("\n\n")) unless wall.warnings.empty?
                rescue ArgumentError => e
                    SIP_ui.error(e.message)
                end # begin
            end # new_whole_gable_wall_dialog

            #------------------------------------------------------
            def self.new_stick_wall_dialog
                selections = SIP_tools.get_selection
                dims = wall_selection_dimensions(selections)
                if dims
                    wall_line, wall_length, wall_height = dims
                    input = self.stick_wall_prompt(wall_length, wall_height, "Insert Stick Wall")
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        SIP_builder.draw_stick_wall(input[3], input[0], input[1], input[2], wall_line)
                    end # if
                end # if
            end # new_stick_wall_dialog

            #------------------------------------------------------
            def self.new_stick_gable_wall_dialog
                selections = SIP_tools.get_selection
                dims = wall_selection_dimensions(selections)
                if dims
                    wall_line, wall_length, wall_height = dims
                    input = self.stick_gable_wall_prompt(wall_length, wall_height, "Insert Stick Gable Wall")
                    if input.nil?
                        puts("Process canceled by user!") if DEBUG
                    else
                        SIP_builder.draw_stick_gable_wall(input[4], input[0], input[1], input[3], wall_line, input[2], input[5], input[6], input[7])
                    end # if
                end # if
            end # new_stick_gable_wall_dialog

            #------------------------------------------------------
            def self.gable_structure_dialog
                SKETCHUP_CONSOLE.clear
                input = self.gable_structure_prompt(40*12, 24*12, 10*12, "Draw Gable Structure")
                if input.nil?
                    puts("Process canceled by user!") if DEBUG
                else
                    SIP_builder.draw_gable_structure(input[0], input[1], input[2], input[3], input[4])
                end # if
            end # gable_structure_dialog

            #------------------------------------------------------
            def self.box_structure_dialog
                SKETCHUP_CONSOLE.clear
                input = self.box_structure_prompt(40*12, 24*12, 10*12, "Draw Box Structure")
                if input.nil?
                    puts("Process canceled by user!") if DEBUG
                else
                    SIP_builder.draw_box_structure(input[0], input[1], input[2], input[3])
                end # if
            end # box_structure_dialog

           #------------------------------------------------------
            def self.layout_panels
=begin
                model = Sketchup.active_model
                entities = model.active_entities
                walls = entities.select {|wall| wall.get_attribute(SIP_DICTIONARY,DEFINITION)=="Wall"}
                puts("Walls found: #{walls.count}")
                SIP_tools.start_undo("Move Walls",true)

                move_to_x = 300*12
                move_to_y = 300*12
                move_to_z = 0

                walls.each {|wall|
                    #puts("Move to: #{move_to_x},#{move_to_y},#{move_to_z}")
                    #puts("Wall: #{wall.definition.name},#{wall.name} ")
                    case wall.name
                    when "Gable Wall"
                        wall_object = SIP_gable.new(object: wall,type:"Gable Wall",definition:"Wall",rake:"Right",pitch:6)
                    when "Eave Wall"
                        wall_object = SIP_wall.new(object: wall,type:"Eave Wall",definition:"Wall")
                    end # case

                    SIP_tools.print_transformation(wall.transformation)
                    componentdefinition = wall.definition
                    point = Geom::Point3d.new move_to_x,move_to_y,move_to_z
                    transformation = Geom::Transformation.new point
                    instance = entities.add_instance componentdefinition, transformation

                    instance.name = wall.name
                    instance.layer = "2 - Building Element - Walls"

                    vector = Geom::Vector3d.new(1, 0, 0)
                    angle_in_degrees = 270
                    angle_in_radians = angle_in_degrees.degrees
                    rotation_transformation = Geom::Transformation.rotation(point, vector, angle_in_radians)
                    instance.transform! rotation_transformation

                    puts("Width: #{wall_object.width}")
                    move_to_x = move_to_x + wall_object.width + 10*12
                    move_to_z = move_to_z + wall_object.thickness
                } # each

                SIP_tools.stop_undo
=end
=begin
                SIP_tools.start_undo("Move Roof",true)

                move_to_z = 0

                entities = model.active_entities
                roofs = entities.select {|roof| roof.get_attribute(SIP_DICTIONARY,DEFINITION)=="Roof"}
                puts("Roofs found: #{roofs.count}")
                roofs.each {|roof|
                    puts("Roof: #{roof.definition.name},#{roof.name} ")
                    roof_object = SIP_roof.new(object: roof)
                    move_to_x = move_to_x + roof_object.left_rake_overhang
                    move_to_y = move_to_y + roof_object.eave_overhang

                    componentdefinition = roof.definition
                    point = Geom::Point3d.new move_to_x,move_to_y,move_to_z
                    transform = Geom::Transformation.new point
                    instance = entities.add_instance componentdefinition, transform
                    instance.name = roof.name
                    instance.layer = "2 - Building Element - Roofs"

                    move_to_x = move_to_x - roof_object.left_rake_overhang
                    move_to_y = move_to_y - roof_object.eave_overhang

                    move_to_x = move_to_x + roof_object.width + 10*12
                } # each

                SIP_tools.stop_undo
=end

                SIP_tools.start_undo("Layout Lumber",true)
                move_to_x = 400*12
                move_to_y = 400*12
                move_to_z = 0

                model = Sketchup.active_model
                entities = model.active_entities
                components = entities.select{|entity| entity.is_a?(Sketchup::ComponentInstance) && ((entity.layer.name == "2 - Building Element - Walls") || (entity.layer.name == "2 - Building Element - Roofs"))}
                puts("Components found: #{components.count}")
                components.each {|component|
                    lumber_count = 0
                    puts("Component: #{component.definition.name} Layer: #{component.layer.name}")
                    lumbers = component.definition.entities.select {|lumber| lumber.get_attribute(SIP_DICTIONARY,DEFINITION)=="SC2x" || lumber.get_attribute(SIP_DICTIONARY,DEFINITION)=="PC2x" || lumber.get_attribute(SIP_DICTIONARY,DEFINITION)=="BS"}
                    puts("Lumber found: #{lumbers.count}")
                    lumbers.each {|lumber|
                        puts("Lumber: #{lumber.definition.name},#{lumber.name}")
                        #lumber.definition.name = component.definition.name + " - " + lumber_count.to_s + " / " + lumber.name
                        componentdefinition = lumber.definition
                        point = Geom::Point3d.new move_to_x,move_to_y,move_to_z
                        transform = Geom::Transformation.new point
                        instance = entities.add_instance componentdefinition, transform
                        instance.name = lumber.name
                        instance.layer = "99 - Lumber Drawings"

                        move_to_y = move_to_y + 12
                        move_to_z = move_to_z + 12
                        lumber_count = lumber_count + 1
                    } # each
                } # each
                SIP_tools.stop_undo

=begin
                model = Sketchup.active_model
                entities = model.active_entities
                edges = entities.select {|entity| entity.is_a?(Sketchup::Edge)}
                edges.each {|edge|
                    puts("Edge length: #{edge.length}")
                    edge.smooth = true
                }
                model = Sketchup.active_model
                selections = model.selection
                volume = 0
                selections.each {|selection|
                    volume = volume + selection.volume/(12*12*12*27)
                } # each
                puts("Volume: #{SIP_draftsman.commify(volume,0)} - Weight: #{SIP_draftsman.commify(volume*4050,0)}")
                puts("Trucks: #{SIP_draftsman.commify(volume/10,0)}")

                if model.get_attribute(SIP_DICTIONARY,MODEL_SET).nil?
                    SIP_draftsman.model_prompt
                end # if
=end
            end # layout_panels

            #------------------------------------------------------
            def self.switch_color
                SIP_tools.start_undo("Switch Color",true)
                model = Sketchup.active_model
                materials = model.materials.sort
                prompts = ["Replacement:"]
                index = 0
                choices = ""
                materials.each {|each_material|
                    if index == 0
                        defaults = [each_material.name]
                        puts("Got here: #{defaults}")
                    end # if
                    puts("Found: #{each_material.name}")
                    choices = choices  + each_material.name + "|"
                    index = index + 1
                }
                puts("Choices: #{choices}")
                list = [choices]
                title = "Colors in Model"
                input = SIP_ui.inputbox(prompts, ["Material"], list, title)
                replacement = input[0]

                prompts = ["Replace:"]
                index = 0
                choices = ""
                materials.each {|each_material|
                    if index == 0
                        defaults = [each_material.name]
                        puts("Got here: #{defaults}")
                    end # if
                    puts("Found: #{each_material.name}")
                    choices = choices  + each_material.name + "|"
                    index = index + 1
                }
                puts("Choices: #{choices}")
                list = [choices]
                title = "Colors in Model"
                input = SIP_ui.inputbox(prompts, ["Material"], list, title)
                replace = input[0]

                puts("Replacement: #{replacement}  Replace: #{replace}")
                 self.change_entities_colors(model.selection, replacement, replace)
                 SIP_tools.stop_undo
            end # switch_color

            #------------------------------------------------------
            def self.change_entities_colors(entities, replacement, replace)
                puts("In change_entities_colors")
                selected_entities = entities.select {|entity| entity.is_a? Sketchup::Face}
                selected_entities = selected_entities.select {|entity|
                    if entity.material
                        entity.material.name == replace
                    end # if
                    }
                    self.replace_face_color(selected_entities, replacement, replace)

                    back_entities = entities.select {|entity| entity.is_a? Sketchup::Face}
                    back_entities = back_entities.select {|entity|
                        if  entity.back_material
                            entity.back_material.name == replace
                        end # if
                    }

                self.replace_face_color(back_entities, replacement, replace)
                selected_entities = entities.select {|entity| entity.is_a? Sketchup::ComponentInstance}
                self.replace_component_color(selected_entities, replacement, replace)
            end # change_entities_colors

            #------------------------------------------------------
            def self.replace_component_color(entities, replacement, replace)
                puts("In replace_component_color")
                entities.each {|entity|
                    if entity.material
                         if entity.material.name == replace
                            entity.material = replacement
                         end # if
                        end # if
                    # search entities in component
                    self.change_entities_colors(entity.definition.entities, replacement, replace)
                }
            end # replace_component_color

            #------------------------------------------------------
            def self.replace_face_color(entities, replacement, replace)
                puts("In replace_face_color")
                entities.each {|entity|
                    if entity.material
                        entity.material = replacement
                    end # if
                    if entity.back_material
                        if entity.back_material.name == replace
                            entity.back_material = replacement
                        end # if
                    end # if
                }
            end # replace_face_color

            #------------------------------------------------------
            def self.interior_wall_takeoff
                SKETCHUP_CONSOLE.show
                SKETCHUP_CONSOLE.clear

                hash_2x4 = Hash.new(0)
                hash_2x6 = Hash.new(0)
                hash_2x8 = Hash.new(0)
                hash_2x10 = Hash.new(0)
                hash_2x12 = Hash.new(0)

                model = Sketchup.active_model
                selected_entities  = model.selection
                puts("Found: #{selected_entities.count}")

                selected_entities.each {|entity|
                    lumber = entity.definition.entities.select {|child| child.is_a?(Sketchup::ComponentInstance)}
                    puts("Found Lumber: #{lumber.count}")
                    lumber.each {|stick|
                        puts("Name: #{stick.definition.name}")
                        if stick.definition.name[0..3] == "SC2x"
                        stick_component = SIP_2x.new(object:stick)
                        case stick_component.purchase_type
                            when "2x4"
                                if stick_component.purchase_length/12.to_i <= 16
                                    hash_2x4[stick_component.purchase_length.to_f] += 1
                                else
                                    answer = []
                                    answer = (stick_component.purchase_length/12.to_i).divmod(16)
                                    #puts("Long: #{stick_component.purchase_length} - #{answer}")
                                    hash_2x4[192.0] = hash_2x4[192.0] + answer[0]
                                    if answer[1] <= 8
                                        hash_2x4[96.0] += 1
                                    else
                                        hash_2x4[answer[1]*12] += 1
                                    end # if
                                end # if
                            when "2x6"
                                if stick_component.purchase_length/12.to_i <= 16
                                    hash_2x6[stick_component.purchase_length.to_f] += 1
                                else
                                    answer = []
                                    answer = (stick_component.purchase_length/12.to_i).divmod(16)
                                    #puts("Long: #{stick_component.purchase_length} - #{answer}")
                                    hash_2x6[192.0] = hash_2x6[192.0] + answer[0]
                                    if answer[1] <= 8
                                        hash_2x6[96.0] += 1
                                    else
                                        hash_2x6[answer[1]*12] += 1
                                    end # if
                                end # if
                            when "2x8"
                                if stick_component.purchase_length/12.to_i <= 16
                                    hash_2x8[stick_component.purchase_length.to_f] += 1
                                else
                                    answer = []
                                    answer = (stick_component.purchase_length/12.to_i).divmod(16)
                                    #puts("Long: #{stick_component.purchase_length} - #{answer}")
                                    hash_2x8[192.0] = hash_2x8[192.0] + answer[0]
                                    if answer[1] <= 8
                                        hash_2x8[96.0] += 1
                                    else
                                        hash_2x8[answer[1]*12] += 1
                                    end # if
                                end # if
                            when "2x10"
                                if stick_component.purchase_length/12.to_i <= 16
                                    hash_2x10[stick_component.purchase_length.to_f] += 1
                                else
                                    answer = []
                                    answer = (stick_component.purchase_length/12.to_i).divmod(16)
                                    #puts("Long: #{stick_component.purchase_length} - #{answer}")
                                    hash_2x10[192.0] = hash_2x10[192.0] + answer[0]
                                    if answer[1] <= 8
                                        hash_2x10[96.0] += 1
                                    else
                                        hash_2x10[answer[1]*12] += 1
                                    end # if
                                end # if
                            when "2x12"
                                if stick_component.purchase_length/12.to_i <= 16
                                    hash_2x12[stick_component.purchase_length.to_f] += 1
                                else
                                    answer = []
                                    answer = (stick_component.purchase_length/12.to_i).divmod(16)
                                    #puts("Long: #{stick_component.purchase_length} - #{answer}")
                                    hash_2x12[192.0] = hash_2x12[192.0] + answer[0]
                                    if answer[1] <= 8
                                        hash_2x12[96.0] += 1
                                    else
                                        hash_2x12[answer[1]*12] += 1
                                    end # if
                                end # if
                        end # case
                    end # if
                    } # each
                } # each
                puts("2x4s:")
                temp = hash_2x4.sort_by {|k,v| k}
                temp.each {|k,v| puts("#{k}: #{v}")}
                puts("2x6s:")
                temp = hash_2x6.sort_by {|k,v| k}
                temp.each {|k,v| puts("#{k}: #{v}")}
                puts("2x8s:")
                temp = hash_2x8.sort_by {|k,v| k}
                temp.each {|k,v| puts("#{k}: #{v}")}
                puts("2x10s:")
                temp = hash_2x10.sort_by {|k,v| k}
                temp.each {|k,v| puts("#{k}: #{v}")}
                puts("2x12s:")
                temp = hash_2x12.sort_by {|k,v| k}
                temp.each {|k,v| puts("#{k}: #{v}")}
            end # interior_wall_takeoff

            #------------------------------------------------------
            def self.test_dialog
                #SIP_draftsman.simpson()

                sips = []

                SKETCHUP_CONSOLE.show
                SKETCHUP_CONSOLE.clear

                # Get a handle to all the materials in the current model.
                model = Sketchup.active_model
                selected_entities = model.active_entities
                puts("Found: #{selected_entities.count}")

                selected_entities.each {|entity|
                    allComponents = entity.definition.entities.select {|child| child.is_a?(Sketchup::ComponentInstance)}
                    selected = allComponents.select {|component| component.get_attribute(SIP_DICTIONARY,DEFINITION) == "SIP"}
                    if selected.count > 0
                        selected.each {|item|
                            sips.push(item)
                        }
                    end# if
                } # each
                puts("Found SIPs: #{sips.count}")
                sips.each {|sip|
                    points = []
                    panel = SIP_panel.new(object:sip)
                    #puts("SIP: #{panel.definition_name}")
                    exterior_faces = panel.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                    exterior_faces.each {|face|
                        index = 0
                        area = face.area
                        point1 = []
                        point2 = []
                        center = [0,0,0]
                        points = face.vertices
                        puts("Point Count: #{points.count}")
                        points.count.times do
                            if index != (points.count - 1)
                                point1 = points[index].position
                                point2 = points[index+1].position
                            else
                                point1 = points[index].position
                                point2 = points[0].position
                            end
                            puts("Point1.[#{index}]: #{point1[0]}, #{point1[1]}, #{point1[2]}")
                            puts("Point2.[#{index}]: #{point2[0]}, #{point2[1]}, #{point2[2]}")
                            center[0] += (point1[0] + point2[0])*(point1[0]*point2[2] - point1[2]*point2[0])
                            center[1] += (point1[2] + point2[2])*(point1[2]*point2[0] - point1[0]*point2[2])

                            index += 1
                        end # do
                        center[0] = (1/(6*area))*center[0]
                        center[1] = (1/(6*area))*center[1]
                        puts("Center: #{center[0]}, #{center[1]}, #{center[2]}")
                }# each


                }# each


           end # test_dialog
        end # SIP_designer
    end # SIP_structures
end # TLH_Structures_LLC
