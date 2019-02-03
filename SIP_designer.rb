module TLH_Structures_LLC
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
                input = UI.inputbox(prompts, defaults, list, "Insert SIP Roof")
                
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
            def self.floor_prompt
                model = Sketchup.active_model

                if not(model.get_attribute(SIP_DICTIONARY,MODEL_SET,false))
                    SIP_draftsman.model_prompt
                end # if

                floor_thickness_default = model.get_attribute(SIP_DICTIONARY,FLOOR_THICKNESS,6.5)
                floor_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_FLOOR_THICKNESSES)
                floor_thickness_str = floor_thickness_prompt_list.text(floor_thickness_default)
                
                prompts = ["Floor Thickness:","Orientation of Panels:"]
                defaults = [floor_thickness_str,"Vertical"]
                list = ["6 1/2''|8 1/4''|10 1/4''|12 1/4''","Vertical|Horizontal"]
                input = UI.inputbox(prompts, defaults, list, "Insert SIP Floor")
                
                if not(input == false)
                    input[0] = floor_thickness_prompt_list.convert_from_string(input[0])
                    return input
                else
                    return nil
                end # if
            end # gable_floor_prompt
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
                            floor_points[1] = [line1.first.x,line2.last.y,line1.first.z]
                            floor_points[2] = line2.last
                            floor_points[3] = line1.first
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
                        end # if
                    else                     
                        UI.messagebox("ERROR MESSAGE#{self}: PLEASE CHOOSE EDGES ON ONLY TWO SIDES OF A FLOOR. #{array_of_points_on_line.count.to_s} SIDES WERE FOUND. EACH SIDE MUST MEET AT A COMMON CORNER.")
                    end # if 
                else
                    UI.messagebox("ERROR MESSAGE#{self}: PLEASE CHOOSE THE EDGES ON TWO SIDES OF A FLOOR.  ONLY ONE WAS FOUND. EACH SIDE MUST MEET AT A COMMON CORNER.")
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
end # TLH_Structures_LLC
