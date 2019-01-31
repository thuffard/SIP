module Sketchup
    module Extensions
        module SIP_structures
            # SIP_draftsman is responsible for managing information about the model
            module SIP_draftsman
                #------------------------------------------------------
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
                        ridge_style = "Yes"
                    else    
                        ridge_style = "No"
                    end # if
                    left_rake_overhang = model.get_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,12)
                    left_rake_overhang = 12
                    right_rake_overhang = model.get_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,12)
                    right_rake_overhang = 12

                    wall_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_WALL_THICKNESSES)
                    roof_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_ROOF_THICKNESSES)
                    beam_depth_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_BEAM_DEPTHS)

                    wall_thickness_str = wall_thickness_prompt_list.text(wall_thickness) 
                    roof_thickness_str = roof_thickness_prompt_list.text(roof_thickness)
                    beam_depth_str = beam_depth_prompt_list.text(beam_depth)

                    standard_header_height = model.get_attribute(SIP_DICTIONARY,STANDARD_HEADER_HEIGHT,80)

                    prompts = ["1st Floor Elev:","2nd Floor Elev:","3rd Floor Elev:","Basement Elev:","Wall Thickness:","Roof Thickness:","Roof Pitch:","Beam Depth:","Eave Overhang:","Plumb Cut Eave:","Ridge Overhang:","Plumb Cut Ridge:","Left Overhang:","Right Overhang:","Header Height:"]

                    defaults = [(first_flr_elevation).inch,(second_flr_elevation).inch,(third_flr_elevation).inch,(basement_elevation).inch,wall_thickness_str,roof_thickness_str,roof_pitch.inch,beam_depth_str,eave_overhang.inch,eave_style,ridge_overhang.inch,ridge_style,left_rake_overhang.inch,right_rake_overhang.inch,standard_header_height.inch]
                    
                    list = ["","","","",wall_thickness_prompt_list.prompt,roof_thickness_prompt_list.prompt,"",beam_depth_prompt_list.prompt,"","Yes|No","","Yes|No","","",""]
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

                        if input[11] == "Yes"
                            input[11] = PLUMB_CUT
                        else
                            input[11] = SQUARE_CUT
                        end # if

                        model.set_attribute(SIP_DICTIONARY,RIDGE_STYLE,input[11])
                        model.set_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,input[12])
                        model.set_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,input[13])
                        model.set_attribute(SIP_DICTIONARY,STANDARD_HEADER_HEIGHT,input[14])

                    end #if
                end # model_prompt
                #------------------------------------------------------
                def where_is_point(face,pt)
                    # Check a point that should be outside the face.
                    pt = Geom::Point3d.new(50, 50, 0)
                    result = face.classify_point(pt)
                    if result == Sketchup::Face::PointOutside
                    puts "#{pt.to_s} is outside the face"
                    end

                    # Check a point that should be outside inside the face.
                    pt = Geom::Point3d.new(1, 1, 0)
                    result = face.classify_point(pt)
                    if result == Sketchup::Face::PointInside
                    puts "#{pt.to_s} is inside the face"
                    end

                    # Check a point that should be on the vertex of the face.
                    pt = Geom::Point3d.new(0, 0, 0)
                    result = face.classify_point(pt)
                    if result == Sketchup::Face::PointOnVertex
                    puts "#{pt.to_s} is on a vertex"
                    end

                    # Check a point that should be on the edge of the face.
                    pt = Geom::Point3d.new(0, 1, 0)
                    result = face.classify_point(pt)
                    if result == Sketchup::Face::PointOnEdge
                    puts "#{pt.to_s} is on an edge of the face"
                    end

                    # Check a point that should be off the plane of the face.
                    pt = Geom::Point3d.new(1, 1, 10)
                    result = face.classify_point(pt)
                    if result == Sketchup::Face::PointNotOnPlane
                    puts "#{pt.to_s} is not on the same plane as the face"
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
                    }
                end # change_attributes                
                #------------------------------------------------------
                def self.take_off
                    model = Sketchup.active_model
                    SKETCHUP_CONSOLE.show
                    SKETCHUP_CONSOLE.clear
                
                    selections = model.active_entities
                    
                    glulam_beams = Hash.new(0)
                    two_bys = Hash.new(0)
                    panels = Hash.new(0)
                    block_splines = Hash.new(0)
                    windows = Hash.new(0)
                    window_type = Hash.new("New Window")
                    window_count = 0
                    doors = Hash.new(0)
                    door_type = Hash.new("New Door")
                    door_count = 0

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
                                when "Wall MOS","Eave Wall","Gable Wall"
                                    walls_count += 1
                                    walls = entity.definition.entities
                                    walls.each {|new_object|
                                        if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                            case new_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                                                when "SIP"
                                                    wall_panels +=1
                                                    panel = SIP_panel.new(object:new_object)
                                                    item = "Wall SIP-" + (panel.thickness.inch).to_s
                                                    panels[item] = panels[item] + panel.area
                                                when "SC2x","PC2x"
                                                    lumber = SIP_2x.new(object:new_object)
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
                                                    item = "Window " + window_type[window.ro].to_s+" @ "+window.ro
                                                    windows[item] = windows[item] + 1
                                                    windows["Windows SF"] = windows["Windows SF"]+window.area
                                                when "Door"
                                                    door = SIP_door.new(object:new_object)
                                                    door_label = ('A'..'Z').to_a
                                                    if door_type[door.ro.to_s] == "New Door"
                                                        door_type[door.ro.to_s] = door_label[door_count]
                                                        door_count += 1
                                                    end # if
                                                    item = "Door " +door_type[door.ro] +" @ "+door.ro
                                                    doors[item] = doors[item] + 1
                                                    doors["Doors SF"] = doors["Doors SF"]+door.area
                                                when "InsulBeam"
                                                    insulbeam_lf = insulbeam_lf+new_object.volume/(11.25*5.5)/12
                                            end # case
                                        end # if
                                    } # each
                                when "Roof","Gable Roof"
                                    roof_count += 1
                                    roofs = entity.definition.entities
                                    roofs.each {|new_object|
                                        if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                            case new_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                                            when "SIP"
                                                roof_panels +=1
                                                panel = SIP_panel.new(object:new_object)
                                                item = "Roof SIP-" + (panel.thickness.inch).to_s
                                                panels[item] = panels[item] + panel.area
                                            when "SC2x","PC2x"
                                                lumber = SIP_2x.new(object:new_object)
                                                item = lumber.beveled? + lumber.purchase_type
                                                two_bys[item] = two_bys[item] + lumber.purchase_length
                                            when "BS"
                                                lumber = SIP_bs.new(object:new_object)
                                                item = lumber.purchase_type
                                                block_splines[item] = block_splines[item] + lumber.purchase_length
                                            end # case
                                        end # if
                                    } # each
                                when "Floor MOS"
                                    puts("Found a floor: #{entity.definition.name}")
                                    floor_count += 1
                                    floors = entity.definition.entities
                                    floors.each {|new_object|
                                        if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                            case new_object.get_attribute(SIP_DICTIONARY,DEFINITION) 
                                                when "SIP"
                                                    roof_panels +=1
                                                    panel = SIP_panel.new(object:new_object)
                                                    item = "Roof SIP-" + (panel.thickness.inch).to_s
                                                    panels[item] = panels[item] + panel.area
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
                                when "6x6 Post"
                                    sixbysix_lf = sixbysix_lf + entity.volume/(5.5*5.5)/12
                                when "ridge beam"
                                    beam = SIP_glulam.new(object:entity)
                                    item = "GL-" + beam.thickness.to_s + " x " + beam.height.to_s
                                    glulam_beams[item] = glulam_beams[item]+beam.purchase_length
                                when "SC2x","PC2x","1.5_11.25_Solid Sawn","2x12 Drop Beam"
                                    lumber = SIP_2x.new(object:new_object)
                                    item = lumber.beveled? + lumber.purchase_type
                                    two_bys[item] = two_bys[item] + lumber.purchase_length
                                when "TJI 360-11.875"
                                    tji11875_lf = tji11875_lf + new_object.volume/117.375
                                when "ITS2.37_11.88"
                                    its237_11875_count += 1
                            end # case
                        end # if
                    } # each
                    
                    puts("6x6 Post: #{SIP_draftsman.commify(sixbysix_lf,1)} lf") if sixbysix_lf > 0
                    puts("3/4'' OSB subfloor: #{SIP_draftsman.commify(osb_sf,1)} sf") if osb_sf > 0
                    puts("11 1/4'' InsulBeam: #{SIP_draftsman.commify(insulbeam_lf,1)} lf") if insulbeam_lf > 0
                    puts("11 7/8'' TJI 360: #{SIP_draftsman.commify(tji11875_lf,1)} lf")if tji11875_lf > 0
                    puts("Simpson ITS 2 3/8'' x 11 7/8'': #{SIP_draftsman.commify(its237_11875_count,0)}")if its237_11875_count > 0
                    glulam_beams.each {|k,v|puts("#{k}: #{SIP_draftsman.commify(v/12,0)} lf")}
                    two_bys.each {|k,v|puts("#{k}: #{SIP_draftsman.commify(v/12,0)} lf")}
                    block_splines.each {|k,v|puts("#{k}: #{SIP_draftsman.commify(v/12,0)} lf")}
                    panels.each {|k,v|puts("#{k}: #{SIP_draftsman.commify(v,1)} sf")}
                    puts("Roof Panels: #{SIP_draftsman.commify(roof_panels,0)}") if roof_panels > 0
                    puts("Wall Panels: #{SIP_draftsman.commify(wall_panels,0)}") if wall_panels > 0
                    windows.each {|k,v|puts("#{k}: #{v}")if k != "Windows SF"}
                    puts("Windows SF: #{windows["Windows SF"]} sf")
                    doors.each {|k,v|puts("#{k}: #{v}")if k != "Doors SF"}
                    puts("Door SF: #{doors["Doors SF"]} sf")
                    puts("There are #{walls_count} wall sections") if walls_count > 0
                    puts("There are #{roof_count} roof sections") if roof_count > 0
                    puts("There are #{floor_count} floor sections") if floor_count > 0
                    
                end # take_off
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
    end # Extensions
end # Sketchup
