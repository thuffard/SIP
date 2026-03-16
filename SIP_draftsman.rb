module TLH_Structures_LLC
    module SIP_structures
        # SIP_draftsman is responsible for managing information about the model
        module SIP_draftsman
            #------------------------------------------------------
            # Creates the dialog for model defaults
            def self.model_prompt
                model = Sketchup.active_model

                model.set_attribute(SIP_DICTIONARY,MODEL_SET,true)
                first_flr_elevation = model.get_attribute(SIP_DICTIONARY,FIRST_FLR_ELEV,0.0)
                second_flr_elevation = model.get_attribute(SIP_DICTIONARY,SECOND_FLR_ELEV,126.0)
                third_flr_elevation = model.get_attribute(SIP_DICTIONARY,THIRD_FLR_ELEV,0.0)
                basement_elevation = model.get_attribute(SIP_DICTIONARY,BASEMENT_ELEV,0.0)
                wall_thickness = model.get_attribute(SIP_DICTIONARY,WALL_THICKNESS,6.5)
                roof_thickness = model.get_attribute(SIP_DICTIONARY,ROOF_THICKNESS,10.25)
                roof_pitch = model.get_attribute(SIP_DICTIONARY,ROOF_PITCH,6.0)
                beam_depth = model.get_attribute(SIP_DICTIONARY,STANDARD_BEAM_DEPTH,24)

                eave_overhang = model.get_attribute(SIP_DICTIONARY,EAVE_OVERHANG,12)
                eave_style = model.get_attribute(SIP_DICTIONARY,EAVE_STYLE,SQUARE_CUT)
                if eave_style == PLUMB_CUT
                    eave_style = "Yes"
                else    
                    eave_style = "No"
                end # if
                ridge_overhang = model.get_attribute(SIP_DICTIONARY,RIDGE_OVERHANG,0)
                ridge_style = model.get_attribute(SIP_DICTIONARY,RIDGE_STYLE,PLUMB_CUT)
                if ridge_style == PLUMB_CUT
                    ridge_style = YES
                else    
                    ridge_style = NO
                end # if
                left_rake_overhang = model.get_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,12)
                right_rake_overhang = model.get_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,12)

                setup_scences = model.get_attribute(SIP_DICTIONARY,SETUP_SCENCES,true)
                if setup_scences == true
                    setup_scences = YES
                else    
                    setup_scences = NO
                end # if

                wall_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_WALL_THICKNESSES)
                roof_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_ROOF_THICKNESSES)
                beam_depth_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_BEAM_DEPTHS)

                wall_thickness_str = wall_thickness_prompt_list.text(wall_thickness) 
                roof_thickness_str = roof_thickness_prompt_list.text(roof_thickness)
                beam_depth_str = beam_depth_prompt_list.text(beam_depth)

                standard_header_height = model.get_attribute(SIP_DICTIONARY,STANDARD_HEADER_HEIGHT,80)

                prompts = ["1st Flr Elev:","2nd Flr Elev:","3rd Flr Elev:","Basement:","Wall Panel:","Roof Panel:","Roof Pitch:","Beam Depth:","Eave Over:","Plumb Eave:","Ridge Over:","Plumb Ridge:","Left Over:","Right Over:","Header Hght.:","Setup Scences:"]

                defaults = [(first_flr_elevation).inch,(second_flr_elevation).inch,(third_flr_elevation).inch,(basement_elevation).inch,wall_thickness_str,roof_thickness_str,roof_pitch.inch,beam_depth_str,eave_overhang.inch,eave_style,ridge_overhang.inch,ridge_style,left_rake_overhang.inch,right_rake_overhang.inch,standard_header_height.inch,setup_scences]
                
                list = ["","","","",wall_thickness_prompt_list.prompt,roof_thickness_prompt_list.prompt,"",beam_depth_prompt_list.prompt,"","Yes|No","","Yes|No","","","","Yes|No"]
                input = UI.inputbox(prompts, defaults, list, "Model Defaults")

                if input == false
                    puts("Process canceled by user!")
                else                       
                    model.set_attribute(SIP_DICTIONARY,FIRST_FLR_ELEV,input[0])
                    model.set_attribute(SIP_DICTIONARY,SECOND_FLR_ELEV,input[1])
                    model.set_attribute(SIP_DICTIONARY,THIRD_FLR_ELEV,input[2])
                    model.set_attribute(SIP_DICTIONARY,BASEMENT_ELEV,input[3])

                    wall_thickness = wall_thickness_prompt_list.convert_from_string(input[4]) 
                    roof_thickness = roof_thickness_prompt_list.convert_from_string(input[5])

                    model.set_attribute(SIP_DICTIONARY,WALL_THICKNESS,wall_thickness)
                    model.set_attribute(SIP_DICTIONARY,ROOF_THICKNESS,roof_thickness)
                    model.set_attribute(SIP_DICTIONARY,ROOF_PITCH,input[6])

                    beam_depth = beam_depth_prompt_list.convert_from_string(input[7])
                    model.set_attribute(SIP_DICTIONARY,STANDARD_BEAM_DEPTH,beam_depth)
                    model.set_attribute(SIP_DICTIONARY,EAVE_OVERHANG,input[8])

                    if input[9] == "Yes"
                        input[9] = PLUMB_CUT
                    else
                        input[9] = SQUARE_CUT
                    end # if
                    model.set_attribute(SIP_DICTIONARY,EAVE_STYLE,input[9])
                    model.set_attribute(SIP_DICTIONARY,RIDGE_OVERHANG,input[10])

                    if input[11] == YES
                        input[11] = PLUMB_CUT
                    else
                        input[11] = SQUARE_CUT
                    end # if

                    model.set_attribute(SIP_DICTIONARY,RIDGE_STYLE,input[11])
                    model.set_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,input[12])
                    model.set_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,input[13])
                    model.set_attribute(SIP_DICTIONARY,STANDARD_HEADER_HEIGHT,input[14])

                    if input[15] == YES
                        input[15] = true
                        self.add_scenes!
                    else
                        input[15] = false
                    end # if
                    model.set_attribute(SIP_DICTIONARY,SETUP_SCENCES,input[15])

                end #if
            end # model_prompt
            #------------------------------------------------------
            def self.add_scenes!
                model = Sketchup.active_model
                layers = model.layers
                SIP_tools.start_undo("Load Default SIP Scenes",true)
                DEFAULT_LAYERS.each {|layer| new = layers.add(layer)}
                pages = model.pages
                DEFAULT_SCENES.each {|scene| 
                    if not(pages[scene].is_a?(Sketchup::Page))
                        page = pages.add(scene) 
                    else 
                        page = pages[scene]
                    end # if
                    puts("Scene: #{scene}") if DEBUG
                    case scene
                    when "Model"
                        # every layer showing
                        SIP_draftsman.setup_layers([true,true,true,true,true,true, # 1-s
                            true,true,true,true, # 2-s
                            true,true,true, # 4-s
                            true,true,true,true,true,true,true, # 5-s
                            true,true,true,false]) # 99-5
                            status = page.use_camera = false
                    when "Panels"
                        SIP_draftsman.setup_layers([false,true,false,false,false,false, # 1-s
                            true,true,true,true, # 2-s
                            true,true,true, # 4-s
                            true,true,true,true,true,true,true, # 5-s
                            false,true,false,false]) # 99-5
                            status = page.use_camera = false
                    when "Panels - No Roof"
                        SIP_draftsman.setup_layers([false,true,false,false,false,false, # 1-s
                            true,true,false,true, # 2-s
                            true,true,true, # 4-s
                            true,true,true,false,true,true,true, # 5-s
                            false,true,false,false]) # 99-5
                            status = page.use_camera = false
                    when "Panels - No Walls"
                        SIP_draftsman.setup_layers([false,false,false,false,false,false, # 1-s
                            true,true,false,false, # 2-s
                            true,true,true, # 4-s
                            true,true,true,false,false,true,true, # 5-s
                            false,true,false,false]) # 99-5
                            status = page.use_camera = false
                    when "Structure"
                        SIP_draftsman.setup_layers([false,false,false,false,false,false, # 1-s
                            true,true,true,true, # 2-s
                            true,true,true, # 4-s
                            true,true,false,false,false,true,true, # 5-s
                            false,true,false,false]) # 99-5
                            status = page.use_camera = false
                    when "Surfaces"
                        SIP_draftsman.setup_layers([true,true,true,true,true,true, # 1-s
                            true,true,true,true, # 2-s
                            true,true,true, # 4-s
                            false,false,false,false,false,false,false, # 5-s
                            false,true,false,false]) # 99-5
                            status = page.use_camera = false
                    when "SIP Help"
                        SIP_draftsman.setup_layers([true,true,true,true,true,true, # 1-s
                            false,false,false,false, # 2-s
                            true,true,true, # 4-s
                            false,false,false,false,false,false,false, # 5-s
                            false,true,false,true]) # 99-5
                            model = Sketchup.active_model
                            view = model.active_view
                            eye = [0,0,1000]
                            target = [0,0,0]
                            up = [0,1,0]
                            new_camera = Sketchup::Camera.new(eye,target,up)
                            view.camera = new_camera
                            view.zoom_extents
                            status = page.use_camera = true
                    end # case
                    page.update(CAMERA_LOCATION+VISIBLE_LAYERS+HIDDEN_GEOMETRY)
                } # each
                pages.selected_page = model.pages["Model"]
                view = model.active_view
                eye = [1000,-1000,100]
                target = [0,0,0]
                up = [0,0,1]
                new_camera = Sketchup::Camera.new(eye,target,up)
                view.camera = new_camera
                view.zoom_extents
            end # add_scenes
            #------------------------------------------------------
            # Sets layer visibility for preset scenes.
            # [0]"1 - Ceiling",
            # [1]"1 - Roof",
            # [2]"1 - Floor",
            # [3]"1 - Wall - Interior",
            # [4]"1 - Walls - Exterior",
            # [5]"1 - Walls - Sides",
            # [6]"2 - Building Element - Floors",
            # [7]"2 - Building Element - Floor Assemblies",
            # [8]"2 - Building Element - Walls",
            # [9]"2 - Building Element - Roofs",
            # [10]"4 - Doors",
            # [11]"4 - Electrical Chases",
            # [12]"4 - Windows",
            # [13]"5 - Engineered Lumber",
            # [14]"5 - Framing",
            # [15]"5 - Panels - Floor",
            # [16]"5 - Panels - Roof",
            # [17]"5 - Panels - Walls",
            # [18]"5 - Panframing",
            # [19]"5 - Subfloor",
            # [20]"99 - Plans",
            # [21]"99 - Gridlines",
            # [22]"99 - Nothing"
            def self.setup_layers(layer_settings)
                model = Sketchup.active_model
                layers = model.layers
                default_layers = DEFAULT_LAYERS.sort
                layer_count = 0
                default_layers.each {|layer_name|
                    puts("[#{layer_count}]#{layer_name} - #{layer_settings[layer_count]}") if DEBUG
                    layer = layers.at(layer_name)
                    layer.visible = layer_settings[layer_count]
                    layer_count += 1
                } # each
               
            end # setup_layers
            #------------------------------------------------------
            def self.load_SIP_help
                SIP_tools.start_undo("Load SIP Help Model",true)
                point = Geom::Point3d.new 0,0,0
                transform = Geom::Transformation.new point
                model = Sketchup.active_model
                entities = model.active_entities
                view = model.active_view
                location = __dir__+"/Models/"
                puts("Looking in: #{location}") if DEBUG
                path = Sketchup.find_support_file "SIP_Structures_Model.skp",location
                
                definitions = model.definitions
                puts("Adding Help File: #{path}") if DEBUG
                componentdefinition = definitions.load path
                instance = entities.add_instance componentdefinition, transform
                instance.explode
                pages = model.pages
                if not(pages["SIP Help"].is_a?(Sketchup::Page))
                    puts("Adding SIP Help scence") if DEBUG
                    page = pages.add("SIP Help")
                    layers = model.layers
                    DEFAULT_LAYERS.each {|layer| new = layers.add(layer)}

                    SIP_draftsman.setup_layers([true,true,true,true,true,true,
                        false,false,false,false,
                        true,true,true,
                        false,false,false,false,false,false,false,
                        false,true,false,true])
                    eye = [0,0,1000]
                    target = [0,0,0]
                    up = [0,1,0]
                    new_camera = Sketchup::Camera.new(eye,target,up)
                    view.camera = new_camera
                    view.zoom_extents
                    status = page.use_camera = true
                    page.update(CAMERA_LOCATION+VISIBLE_LAYERS+HIDDEN_GEOMETRY)
                else
                    page = pages["SIP Help"]
                    puts("Selecting #{page.name}") if DEBUG
                    camera = page.camera
                    view.camera = camera
                    pages.selected_page = page
                    view.zoom_extents
                    page.update(CAMERA_LOCATION+VISIBLE_LAYERS+HIDDEN_GEOMETRY)
                    pages.selected_page = page
                    end #if 
                SIP_tools.stop_undo
            end # load_SIP_help
            #------------------------------------------------------
            def self.instance_number(entity)
                instance = entity.definition.name
                index = instance.index("#")
                if index.nil?
                    return 0
                else
                    return instance[(index+1)..instance.length].to_i
                end # if
            end # instance_number
            #------------------------------------------------------
            def self.where_is_point(face,pt)
                # Check a point that should be outside the face.
                pt = Geom::Point3d.new(50, 50, 0)
                result = face.classify_point(pt)
                if result == Sketchup::Face::PointOutside
                    puts "#{pt.to_s} is outside the face"  if DEBUG
                end

                # Check a point that should be outside inside the face.
                pt = Geom::Point3d.new(1, 1, 0)
                result = face.classify_point(pt)
                if result == Sketchup::Face::PointInside
                    puts "#{pt.to_s} is inside the face" if DEBUG
                end

                # Check a point that should be on the vertex of the face.
                pt = Geom::Point3d.new(0, 0, 0)
                result = face.classify_point(pt)
                if result == Sketchup::Face::PointOnVertex
                    puts "#{pt.to_s} is on a vertex" if DEBUG
                end

                # Check a point that should be on the edge of the face.
                pt = Geom::Point3d.new(0, 1, 0)
                result = face.classify_point(pt)
                if result == Sketchup::Face::PointOnEdge
                    puts "#{pt.to_s} is on an edge of the face" if DEBUG
                end

                # Check a point that should be off the plane of the face.
                pt = Geom::Point3d.new(1, 1, 10)
                result = face.classify_point(pt)
                if result == Sketchup::Face::PointNotOnPlane
                    puts "#{pt.to_s} is not on the same plane as the face" if DEBUG
                end
            end # where_is_point
            #------------------------------------------------------
            def self.set_attribute_prompt(selection)
                type = selection.get_attribute(SIP_DICTIONARY,TYPE,"not set")
                definition = selection.get_attribute(SIP_DICTIONARY,DEFINITION,"not set")
                prompts = ["Dictionary Name:",  "Type Attribute:","Definition Attribute:","Apply to:"]
                defaults = [SIP_DICTIONARY,type,definition,"All"]
                list = [SIP_DICTIONARY, "", "","All|One-by-One"]
                input = UI.inputbox(prompts, defaults, list, "Set Attributes")
                if not(input == false)
                    return input
                else
                    return input = []
                end # if
            end # set_attribute_prompt
            #-----------------------------------------------------
            def self.change_attributes
                selections = SIP_tools.get_selection
                prompt = []
                selections.each {|selection|
                    if (prompt.count == 0) || (prompt[3] == "One-by-One")
                        prompt = SIP_draftsman.set_attribute_prompt(selection)
                        if prompt[1] == "not set"
                            puts("Delete type: #{prompt[1]}")
                            selection.delete_attribute(prompt[0],TYPE)
                        else
                            selection.set_attribute(prompt[0],TYPE,prompt[1])
                        end #if
                        if prompt[2] == "not set"
                            puts("Delete definition: #{prompt[2]}")
                            selection.delete_attribute(prompt[0],DEFINITION)
                        else
                            selection.set_attribute(prompt[0],DEFINITION,prompt[2])
                        end #if
                    elsif prompt[3] = "All"
                        if prompt[1] == "not set"
                            puts("Delete type: #{prompt[1]}")
                            selection.delete_attribute(prompt[0],TYPE)
                        else
                            selection.set_attribute(prompt[0],TYPE,prompt[1])
                        end #if
                        if prompt[2] == "not set"
                            puts("Delete definition: #{prompt[2]}")
                            selection.delete_attribute(prompt[0],DEFINITION)
                        else
                            selection.set_attribute(prompt[0],DEFINITION,prompt[2])
                        end #if
                            
                    end # if
                    if prompt.count == 0
                        UI.messagebox("You canceled the processes.  Setting attributes will be interrupted")
                        break
                    end # if
                } #each
            end # change_attributes                
            #------------------------------------------------------
            def self.take_off
                model = Sketchup.active_model
                SKETCHUP_CONSOLE.show
                SKETCHUP_CONSOLE.clear
            
                selections = model.active_entities
                
                glulam_beams = Hash.new(0)
                lvl_beams = Hash.new(0)
                two_bys = Hash.new(0)
                panel_totals = Hash.new(0)
                panel_sf = Hash.new(0)
                panel_count = Hash.new(0)
                block_splines = Hash.new(0)
                windows = Hash.new(0)
                window_type = Hash.new("New Window")
                window_count = 0
                doors = Hash.new(0)
                door_type = Hash.new("New Door")
                door_count = 0

                sip_seal = 0
                sip_tape = 0

                roof_panels = 0
                roof_count = 0
                floor_panels = 0
                floor_count = 0
                wall_panels = 0
                walls_count = 0
                sixbysix_lf = 0
                osb_sf = 0
                spline55_lf = 0
                spline925_lf = 0
                insulbeam_lf = 0
                tji11875_lf = 0
                its237_11875_count = 0

                selections.each {|entity|
                    if entity.is_a?(Sketchup::ComponentInstance)
                        case entity.name 
                            when "Wall MOS","Eave Wall","Gable Wall","Solid Core Eave Wall","Solid Core Gable Wall","Stick Gable Wall","Stick Wall"
                                walls_count += 1
                                walls = entity.definition.entities
                                walls.each {|new_object|
                                    if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                        case new_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                                            when "SIP"                                                
                                                wall_panels +=1
                                                panel = SIP_panel.new(object:new_object)
                                                core_thickness = (panel.thickness.round(3)-2*SEVEN_SIXTEENTHS).to_s
                                                item = "Wall Panel," + core_thickness+ "," + panel.blank
                                                panel_sf[item] = panel_sf[item] + panel.area

                                                item = "Wall Panel," + core_thickness
                                                panel_totals[item] = panel_totals[item] + panel.area

                                                item = "Wall Panel," + core_thickness + " x " + panel.blank
                                                # puts("#{panel.definition_name} #{panel.blank}")
                                                panel_count[item] += 1
                                                sip_seal += panel.sip_seal
                                                sip_tape += panel.sip_tape
                                            when "SC2x","PC2x"
                                                lumber = SIP_2x.new(object:new_object)
                                                if lumber.thickness > 5.5
                                                    #puts("Thick lumber: #{lumber.definition_name}:#{lumber.thickness.inch.to_s}:#{lumber.purchase_type}")
                                                end # if
                                                item = lumber.beveled? + lumber.purchase_type
                                                two_bys[item] = two_bys[item] + lumber.purchase_length
                                            when "BS"
                                                lumber = SIP_bs.new(object:new_object)
                                                item = lumber.purchase_type
                                                block_splines[item] = block_splines[item] + lumber.purchase_length
                                            when "Window"
                                                window = SIP_window.new(object:new_object)
                                                window_label = (1..100).to_a
                                                if window_type[window.ro.to_s] == "New Window"
                                                    window_type[window.ro.to_s] = window_label[window_count]
                                                    window_count += 1
                                                end # if
                                                item = "Window " + window_type[window.ro].to_s+" @, "+window.ro
                                                windows[item] = windows[item] + 1
                                                windows["Windows SF"] = windows["Windows SF"]+window.area
                                            when "Door"
                                                door = SIP_door.new(object:new_object)
                                                door_label = ('A'..'Z').to_a
                                                if door_type[door.ro.to_s] == "New Door"
                                                    door_type[door.ro.to_s] = door_label[door_count]
                                                    door_count += 1
                                                end # if
                                                item = "Door " +door_type[door.ro] +" @, "+door.ro
                                                doors[item] = doors[item] + 1
                                                doors["Doors SF"] = doors["Doors SF"]+door.area
                                            when "InsulBeam"
                                                insulbeam_lf = insulbeam_lf+new_object.volume/(11.25*5.5)/12
                                        end # case
                                    end # if
                                } # each
                            when "Roof","Gable Roof"
                                puts("Found Roof")  if DEBUG
                                roof_count += 1
                                roofs = entity.definition.entities
                                roofs.each {|new_object|
                                    if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                        case new_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                                        when "SIP"
                                            roof_panels +=1
                                            panel = SIP_panel.new(object:new_object)
                                            core_thickness = (panel.thickness.round(3)-2*SEVEN_SIXTEENTHS).to_s
                                            item = "Roof Panel," + core_thickness + "," + panel.blank
                                            panel_sf[item] = panel_sf[item] + panel.area

                                            item = "Roof Panel," + core_thickness
                                            panel_totals[item] = panel_totals[item] + panel.area

                                            item = "Roof Panel," + core_thickness + " x " + panel.blank
                                            panel_count[item] += 1
                                            puts("Panel: #{panel.definition}")
                                            sip_seal += panel.sip_seal
                                            sip_tape += panel.sip_tape
                                        when "SC2x","PC2x"                                        
                                            lumber = SIP_2x.new(object:new_object)
                                            puts("Lumber: #{lumber.definition}") if DEBUG
                                            item = lumber.beveled? + lumber.purchase_type
                                            if lumber.thickness > 9.25
                                                puts("Thick lumber: #{lumber.definition}:#{lumber.thickness.inch.to_s}:#{lumber.purchase_type}") if DEBUG
                                            end # if
                                            two_bys[item] = two_bys[item] + lumber.purchase_length
                                        when "BS"
                                            lumber = SIP_bs.new(object:new_object)
                                            if lumber.purchase_type == "BS-12"
                                                #puts("BS too big: #{lumber.definition_name} width: #{lumber.thickness}")
                                            end # if
                                            item = lumber.purchase_type
                                            block_splines[item] = block_splines[item] + lumber.purchase_length
                                        when "Window"
                                            window = SIP_window.new(object:new_object)
                                            window_label = (1..100).to_a
                                            if window_type[window.ro.to_s] == "New Window"
                                                window_type[window.ro.to_s] = window_label[window_count]
                                                window_count += 1
                                            end # if
                                            item = "Window " + window_type[window.ro].to_s+" @, "+window.ro
                                            windows[item] = windows[item] + 1
                                            windows["Windows SF"] = windows["Windows SF"]+window.area
                                        when "Door"
                                            door = SIP_door.new(object:new_object)
                                            door_label = ('A'..'Z').to_a
                                            if door_type[door.ro.to_s] == "New Door"
                                                door_type[door.ro.to_s] = door_label[door_count]
                                                door_count += 1
                                            end # if
                                            item = "Door " +door_type[door.ro] +" @, "+door.ro
                                            doors[item] = doors[item] + 1
                                            doors["Doors SF"] = doors["Doors SF"]+door.area
                                        end # case
                                    end # if
                                } # each
                            when "Floor MOS","Floor"
                                puts("Found a floor: #{entity.definition.name}") if DEBUG
                                floor_count += 1
                                floors = entity.definition.entities
                                floors.each {|new_object|
                                    if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                        case new_object.get_attribute(SIP_DICTIONARY,DEFINITION) 
                                            when "SIP"
                                                floor_panels +=1
                                                panel = SIP_panel.new(object:new_object)
                                                core_thickness = (panel.thickness.round(3)-2*SEVEN_SIXTEENTHS).to_s
                                                item = "Floor Panel," + core_thickness + "," + panel.blank
                                                panel_sf[item] = panel_sf[item] + panel.area

                                                item = "Floor Panel," + core_thickness
                                                panel_totals[item] = panel_totals[item] + panel.area
    
                                                item = "Floor Panel," + core_thickness + " x " + panel.blank
                                                panel_count[item] += 1
                                                sip_seal += panel.sip_seal
                                                sip_tape += panel.sip_tape
                                            when "SC2x","PC2x","1.5_11.25_Solid Sawn","2x12 Drop Beam"
                                                lumber = SIP_2x.new(object:new_object)
                                                item = lumber.beveled? + lumber.purchase_type
                                                two_bys[item] = two_bys[item] + lumber.purchase_length
                                            when "BS"
                                                lumber = SIP_bs.new(object:new_object)
                                                item = lumber.purchase_type
                                                block_splines[item] = block_splines[item] + lumber.purchase_length
                                            when "Subfloor"
                                                osb_sf = osb_sf + new_object.volume/(0.75)/12
                                            when "Post"
                                                sixbysix_lf = sixbysix_lf + new_object.volume/(5.5*5.5)/12
                                            when "TJI 360-11.875"
                                                tji11875_lf = tji11875_lf + new_object.volume/117.375
                                            when "ITS2.37_11.88"
                                                its237_11875_count += 1
                                        end # case
                                    end # if
                                } # each
                            when "subfloor"
                                osb_sf = osb_sf + entity.volume/(0.75)/12
                            when "6x6 Post","Beam Post"
                                sixbysix_lf = sixbysix_lf + entity.volume/(5.5*5.5)/12
                            when "ridge beam","Glulam"
                                beam = SIP_glulam.new(object:entity)
                                if beam.height > 24
                                    #puts("Definition name: #{beam.definition_name}")
                                    #puts("Beam height: #{SIP_draftsman.commify(beam.height,3)}")
                                end # if
                                item = "GL-" + beam.thickness.round(3).to_s + "x" + (beam.height.round(3)).to_s
                                glulam_beams[item] = glulam_beams[item]+beam.purchase_length
                            when "lvl","LVL"
                                beam = SIP_glulam.new(object:entity)
                                if beam.height > 24
                                    #puts("Definition name: #{beam.definition_name}")
                                    #puts("Beam height: #{SIP_draftsman.commify(beam.height,3)}")
                                end # if
                                item = "LVL-" + beam.thickness.round(3).to_s + "x" + (beam.height.round(3)).to_s
                                lvl_beams[item] = lvl_beams[item]+beam.purchase_length
                            when "SC2x","PC2x","1.5_11.25_Solid Sawn","2x12 Drop Beam"
                                lumber = SIP_2x.new(object:new_object)
                                item = lumber.beveled? + lumber.purchase_type
                                two_bys[item] = two_bys[item] + lumber.purchase_length
                                if item == "PC2x4" 
                                    puts("!!!!!!!!!!!!!Found #{lumber}") if DEBUG
                                end
                            when "TJI 360-11.875"
                                tji11875_lf = tji11875_lf + new_object.volume/117.375
                            when "ITS2.37_11.88"
                                its237_11875_count += 1
                        end # case
                    end # if
                } # each
                

                puts("6x6 Post,#{sixbysix_lf}") if sixbysix_lf > 0
                puts("3/4'' OSB subfloor,#{osb_sf}") if osb_sf > 0
                puts("11 1/4'' InsulBeam,#{insulbeam_lf}") if insulbeam_lf > 0
                puts("11 7/8'' TJI 360,#{tji11875_lf}")if tji11875_lf > 0
                puts("Simpson ITS 2 3/8'' x 11 7/8'',#{its237_11875_count}")if its237_11875_count > 0
                glulam_beams.each {|k,v|puts("#{k}, #{v/12}")}
                lvl_beams.each {|k,v|puts("#{k}, #{v/12}")}
                two_bys.each {|k,v|puts("#{k}, #{v/12}")}
                block_splines.each {|k,v|puts("#{k}, #{v/12}")}
                puts("SIP Seal Tubes, #{sip_seal}")
                puts("SIP Tape Rolls, #{sip_tape}")
                puts("#################")
                puts("Panel Square Footage:")
                panel_sf.each {|k,v|puts("#{k}, #{v.round(2).to_s}")}
                puts("#################")
                puts("Panel Total Square Footage:")
                panel_totals.each {|k,v|puts("#{k}, Total: ,#{v.round(2).to_s}")}
                puts("#################") if roof_panels+wall_panels+floor_panels > 0
                puts("Panel Count:")if roof_panels+wall_panels+floor_panels > 0
                
                sort_key_value(panel_count).each {|k,v|puts("#{k} - #{v.to_s}")}
                
                puts("#################") if roof_panels > 0
                puts("Roof Panels: ,#{SIP_draftsman.commify(roof_panels,0)}") if roof_panels > 0
                puts("#################")if wall_panels > 0
                puts("Wall Panels: ,#{SIP_draftsman.commify(wall_panels,0)}") if wall_panels > 0
                puts("#################")if floor_panels > 0
                puts("Floor Panels: ,#{SIP_draftsman.commify(floor_panels,0)}") if floor_panels > 0
                puts("#################") if windows["Windows SF"] > 0
                windows.each {|k,v|puts("#{k}: #{v}")if k != "Windows SF"}
                puts("Windows Total SF: ,#{windows["Windows SF"]} sf") if windows["Windows SF"] > 0
                puts("#################")
                doors.each {|k,v|puts("#{k}: #{v}")if k != "Doors SF"}
                puts("Door Total SF: ,#{doors["Doors SF"]}") if doors["Doors SF"] > 0
                puts("#################")
                puts("There are #{walls_count} wall sections") if walls_count > 0
                puts("There are #{roof_count} roof sections") if roof_count > 0
                puts("There are #{floor_count} floor sections") if floor_count > 0
                
            end # take_off
            #------------------------------------------------------
            def self.simpson
                SKETCHUP_CONSOLE.show
                SKETCHUP_CONSOLE.clear
            
                model = Sketchup.active_model
                selections = model.selection
                puts("Found entities: #{selections.count}")
                simpson = Hash.new(0)

                selections.each {|entity|
                    if entity.is_a?(Sketchup::Group) or entity.is_a?(Sketchup::ComponentInstance)
                        #puts("Found a component")
                        SIP_draftsman.report_simpson(simpson, entity)
                    end #if
                } #each
                sort_key_value(simpson).each {|k,v| puts("#{k}: #{v}")}

            end #simpson
            #------------------------------------------------------
            def self.report_simpson(simpson, entity)
                #puts("Step into: #{entity.definition.name} on Layer: #{entity.layer.name}")
                if entity.layer.name == "5 - Engineered Straps"
                    #puts("Strap: #{entity.definition.name}")
                    simpson[entity.definition.name] += 1
                else
                    entity.definition.entities.each {|child|
                        if child.is_a?(Sketchup::ComponentInstance) or child.is_a?(Sketchup::Group)
                            self.report_simpson(simpson,child)
                        end #if
                    } #each
                end #if
            end #report_simpson
            #------------------------------------------------------
            def self.sort_key_value(hash_values)
                new_hash = Hash.new(0)

                count = 0
                count_array = []
                hash_values.each {|k,v|
                    count_array[count] = ["#{k}?#{v.to_s}"]
                    count += 1
                } # each
                sorted_array = count_array.sort
                sorted_array.reverse!
                sorted_array.each {|value|
                    string_value = value.to_s
                    split = string_value.to_s.rindex('?')
                    k = string_value[2..split-1]
                    v = string_value[split+1..string_value.length-3]
                    new_hash[k] = v
                }
                return new_hash

            end # sort_key_value
            #------------------------------------------------------
            def self.correct_attributes
                model = Sketchup.active_model
                entities = model.active_entities

                walls = entities.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION) == "Wall"}
                puts("Found #{walls.count} walls")
                walls.each {|wall|
                    entities_in_wall = wall.definition.entities 
                    panels = entities_in_wall.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION) == "SIP"}
                    puts("Found #{panels.count} panels")
                    panels.each {|panel|
                        panel_entities = panel.definition.entities
                        faces = panel_entities.select {|entity| entity.get_attribute(SIP_DICTIONARY,"type") == "exterior"}
                        if faces.count > 1
                            puts("Panel: #{panel.definition.name}")
                            puts("Found #{faces.count} exterior faces")
                            faces.sort_by! {|face|-face.area}
                            count = 0
                            faces.each  {|face|
                                puts("Area: #{face.area}")
                                if count != 0
                                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                                    SIP_painter.add_materials(face,"foam",true)
                                end # if
                                count += 1
                            } # each
                        end # if
                    } # each
                } # each
                beams = entities.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION) == "Ridge Beam"}
                beams.each {|beam|
                    beam_entities = beam.definition.entities
                    faces = beam_entities.select {|entity| entity.get_attribute(SIP_DICTIONARY,"type") == "exterior"}
                    if faces.count > 1
                        puts("Beam: #{beam.definition.name}")
                        puts("Found #{faces.count} exterior faces")
                        faces.sort_by! {|face|-face.area}
                        count = 0
                        faces.each  {|face|
                            puts("Area: #{face.area}")
                            if count != 0
                                face.set_attribute SIP_DICTIONARY, TYPE, "side"
                            end # if
                            count += 1
                        } # each
                    end # if
                } # each

            end # correct_attributes
            #------------------------------------------------------
            def self.correct
                puts("Correcting Eaves")
                model = Sketchup.active_model
                entities = model.active_entities
                components = entities.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                roofs = components.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "Gable Roof"}
                puts("Found: #{roofs.count} roofs")
                roofs.each {|roof|
                    end_caps = roof.definition.entities.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)=="Eave End Cap"}
                    puts("Found: #{end_caps.count} end caps")
                    end_caps.each {|each_end_cap|
                        each_end_cap.set_attribute(SIP_DICTIONARY,TYPE,"Beveled Eave End Cap")
                        each_end_cap.set_attribute(SIP_DICTIONARY,DEFINITION,"PC2x")
                        each_end_cap.name = "Beveled Eave End Cap"

                        name = each_end_cap.definition.name
                        puts("Found: #{name}")
                        name_len = name.length
                        id_index = name.rindex("#")
                        if id_index.nil?
                            id_index = 0
                        end # if
                        id = "PC2x" + name[id_index,name_len-id_index]
                        puts("ID: #{id}")
                        each_end_cap.definition.name = id
                    } # each

                } # each
            end # correct
            #------------------------------------------------------
            def self.points_info
                SKETCHUP_CONSOLE.show
                SKETCHUP_CONSOLE.clear
                model = Sketchup.active_model
                selection = model.selection            
                corners = SIP_tools.corners(selection)
                lower = SIP_tools.min_points(corners)
                upper = SIP_tools.max_points(corners)
                SIP_draftsman.display_points_array(corners)
                SIP_draftsman.display_points_array(lower)
                SIP_draftsman.display_points_array(upper)
                puts("Distance #{SIP_tools.distance_2pts(lower[0],upper[0])}")
            end # points_info
            #------------------------------------------------------
            def self.display_point_array(point)
                puts("(#{point[0].inch},#{point[1].inch},#{point[2].inch})")
                puts("#--------------------\n")
            end # display_point_array
            #------------------------------------------------------
            def self.display_points_array(points)
                point_count = 1
                points.each {|point|
                    puts("#{point_count}:(#{point[0].inch},#{point[1].inch},#{point[2].inch})")
                    point_count +=1
                }
                puts("#--------------------\n")

            end # display_points_array
            #------------------------------------------------------
            def self.display_insertion_point(entity)
                if entity.nil?
                    entity = SIP_tools.get_first_selection
                end # if
                if entity.is_a?(Sketchup::ComponentInstance)
                    point = entity.definition.insertion_point
                    trans = entity.transformation
                    insert_point = point.transform(trans)
                    puts("Insertion Point for #{entity.definition.name}: #{insert_point}")
                    return insert_point
                elsif entity.is_a?(Sketchup::Face)
                    edges = entity.loop.edges
                    puts("Found Face with loop: ")
                    edges.each {|edge| puts(count+edge)
                    count +=1
                    }
                elsif entity.is_a?(Sketchup::Edge)
                    puts("Found Edge")
                elsif entity.is_a?(Sketchup::Vertex)
                    puts("Found Vertex")
                elsif entity.is_a?(Sketchup::Group)
                    puts("Found Group")
                else
                    UI.messagebox("ERROR MESSAGE: UNKNOWN TYPE SELECTED - EXPECTING A COMPONENT")
                    return nil
                end # if
            end # display_insertion_point
            #------------------------------------------------------
            def self.display_object_information(entity)
                SKETCHUP_CONSOLE.clear
                if entity.nil?
                    entity = SIP_tools.get_first_selection
                end # if
                if entity.is_a?(Sketchup::ComponentInstance)
                    #SIP_tools.display_insertion_point(entity)
                    definition = entity.get_attribute(SIP_DICTIONARY,DEFINITION)
                    type = entity.get_attribute(SIP_DICTIONARY,TYPE)
                    selected = SIP_object.new(type:type,definition:definition,object:entity)
                    selected.display_information
                end # if 
            end # display_object_information
            #------------------------------------------------------
            def self.display_vertices(vertex_array)
                count = 0
                vertex_array.each {|vertex|
                    puts("Position[#{count}]: #{vertex.position.to_s}")
                    count += 1
                }                   
            end # display_vertices
            #------------------------------------------------------
            def self.commify(num,decimals)
                decimals = decimals.abs
                format_str = "%."+ decimals.to_s + "f"
                str = format_str % num
                if decimals == 0
                    condition = 3
                else 
                    condition = 4
                end # if
                if str.length > (condition+decimals)
                    str = str.insert(-condition-1-decimals,',')
                end #if
                return str
            end #commify                
        end # SIP_draftsman
    end # SIP_structures
end # TLH_Structures_LLC
