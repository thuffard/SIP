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
                    left_rake_overhang = model.get_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,12)
                    right_rake_overhang = model.get_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,12)

                    wall_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_WALL_THICKNESSES)
                    roof_thickness_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_ROOF_THICKNESSES)
                    beam_depth_prompt_list = SIP_prompt_list.new(constant_array:AVAILABLE_BEAM_DEPTHS)

                    wall_thickness_str = wall_thickness_prompt_list.text(wall_thickness) 
                    roof_thickness_str = roof_thickness_prompt_list.text(roof_thickness)
                    beam_depth_str = beam_depth_prompt_list.text(beam_depth)

                    prompts = ["1st Floor Elev:","2nd Floor Elev:","3rd Floor Elev:","Basement Elev:","Wall Thickness:","Roof Thickness:","Roof Pitch:","Beam Depth:","Eave Overhang:","Left Overhang:","Right Overhang:"]

                    defaults = [(first_flr_elevation).inch,(second_flr_elevation).inch,(third_flr_elevation).inch,(basement_elevation).inch,wall_thickness_str,roof_thickness_str,roof_pitch.inch,beam_depth_str,eave_overhang.inch,left_rake_overhang.inch,right_rake_overhang.inch]
                    
                    list = ["","","","",wall_thickness_prompt_list.prompt,roof_thickness_prompt_list.prompt,"",beam_depth_prompt_list.prompt,"","",""]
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
                        model.set_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,input[9])
                        model.set_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,input[10])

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
                            prompt = self.set_attribute_prompt(selection)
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
                
                    selections = model.active_entities
                    
                    roof_area = 0
                    roof_panels = 0
                    roof_count = 0
                    floor_area = 0
                    floor_panels = 0
                    floor_count = 0
                    wall_area = 0
                    wall_panels = 0
                    walls_count = 0
                    twobysix_lf = 0
                    twobyten_lf = 0
                    twobytwelve_lf = 0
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
                                        case new_object.name
                                            when "SIP", "Panel","Sill Panel","Header Panel"
                                                wall_panels +=1
                                                #puts("#{new_object.definition.name}-Volume: #{new_object.volume/144/12}")
                                                wall_area = wall_area + (new_object.volume/6.5/144)
                                            when "End Cap","Bottom_Plate","Top_Plate","Buck","Cripple","Jack","King",
                                                #puts("#{new_object.definition.name} length: #{new_object.volume/(5.5*1.5)/12}")
                                                twobysix_lf = twobysix_lf + new_object.volume/(5.5*1.5)/12
                                            when "Wall Spline","Floor Spline"
                                                spline55_lf = spline55_lf + new_object.volume/(5.5*3)/12
                                            when "Header"
                                                insulbeam_lf = insulbeam_lf +1
                                        end # case
                                    end # if
                                } # each
                            when "Roof","Gable Roof"
                                roof_count += 1
                                roofs = entity.definition.entities
                                roofs.each {|new_object|
                                    if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                        case new_object.name
                                            when "SIP"
                                                roof_panels +=1
                                                #puts("#{new_object.definition.name}-Volume: #{new_object.volume/144/12}")
                                                roof_area = roof_area + (new_object.volume/10.25/144)
                                            when "End Cap","Bottom_Plate","Top_Plate","Buck"
                                                #puts("#{new_object.definition.name} length: #{new_object.volume/(9.25*1.5)/12}")
                                                twobyten_lf = twobyten_lf + new_object.volume/(9.25*1.5)/12
                                            when "Roof Spline","Wall Spline"
                                                spline925_lf = spline925_lf + new_object.volume/(9.25*3)/12
                                        end # case
                                    end # if
                                } # each
                            when "Floor MOS"
                                puts("Found a floor: #{entity.definition.name}")
                                floor_count += 1
                                floors = entity.definition.entities
                                floors.each {|new_object|
                                    if (new_object.is_a?(Sketchup::ComponentInstance) || new_object.is_a?(Sketchup::Group))
                                        case new_object.name 
                                            when "Floor"
                                                floor_panels +=1
                                                #puts("#{new_object.definition.name}-Volume: #{new_object.volume/144/12}")
                                                floor_area = floor_area + (new_object.volume/6.5/144)
                                            when "End Cap","Bottom_Plate","Top_Plate","Buck"
                                                #puts("#{new_object.definition.name} length: #{new_object.volume/(5.5*1.5)/12}")
                                                twobysix_lf = twobysix_lf + new_object.volume/(5.5*1.5)/12
                                            when "Wall Spline","Floor Spline"
                                                spline55_lf = spline55_lf + new_object.volume/(5.5*3)/12
                                            when "Subfloor"
                                                osb_sf = osb_sf + new_object.volume/(0.75)/12
                                            when "6x6 Post"
                                                sixbysix_lf = sixbysix_lf + new_object.volume/(5.5*5.5)/12
                                            when "1.5_11.25_Solid Sawn","2x12 Drop Beam"
                                                twobytwelve_lf = twobytwelve_lf + new_object.volume/(11.25*1.5)/12
                                            when "TJI 360-11.875"
                                                tji11875_lf = tji11875_lf + new_object.volume/117.375
                                            when "ITS2.37_11.88"
                                                its237_11875_count += 1
                                    end # case
                                    end # if
                                } # each
                            end # if
                        end # case
                    } # each
                    if wall_panels > 0 
                        puts("Wall Area = #{self.commify(wall_area)}sf in #{wall_panels} panels in #{walls_count} walls.  Average SF: #{self.commify(wall_area/wall_panels)}") 
                    end
                    if roof_panels > 0 
                        puts("Roof Area = #{self.commify(roof_area)}sf in #{roof_panels} panels in #{roof_count} roofs.  Average SF: #{self.commify(roof_area/roof_panels)}") 
                    end
                    if floor_panels > 0 
                        puts("Floor Area = #{self.commify(floor_area)}sf in #{floor_panels} panels in #{floor_count} floors.  Average SF: #{self.commify(floor_area/floor_panels)}") 
                    end
                    
                    puts("#{self.commify(twobysix_lf)}lf of 2x6.")
                    puts("#{self.commify(twobyten_lf)}lf of 2x10.")
                    puts("#{self.commify(twobytwelve_lf)}lf of 2x12.")
                    puts("#{self.commify(sixbysix_lf)}lf of 6x6.")
                    puts("#{self.commify(spline55_lf)}sf of 3/4'' OSB subfloor.")
                    puts("#{self.commify(spline925_lf)}lf of 9 1/4'' BS.")
                    puts("#{self.commify(insulbeam_lf)}lf of 11 1/4'' insulbeam.")
                    puts("#{self.commify(tji11875_lf)}lf of 11 7/8'' TJI 360.")
                    puts("#{self.commify(its237_11875_count)} of Simpson ITS 2 3/8'' x 11 7/8''.")
                    
                end # take_off
                #------------------------------------------------------
                def self.points_info
                    SKETCHUP_CONSOLE.show
                    SKETCHUP_CONSOLE.clear
                    model = Sketchup.active_model
                    selection = model.selection            
                    corners = SIP_tools.corners(selection)
                    lower = SIP_tools.min_points(corners)
                    upper = SIP_tools.max_points(corners)
                    self.display_points_array(corners)
                    self.display_points_array(lower)
                    self.display_points_array(upper)
                    puts("Distance #{self.distance_2pts(lower[0],upper[0])}")
                end # points_info
                #------------------------------------------------------
                def self.display_point_array(point)
                    puts("(#{point[0].inch},#{point[1].inch},#{point[2].inch})")
                    puts("#--------------------\n")
                end # display_points_array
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
                        entity = self.get_first_selection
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
                        entity = self.get_first_selection
                    end # if
                    if entity.is_a?(Sketchup::ComponentInstance)
                        #self.display_insertion_point(entity)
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
                def self.commify(num)
                    str = "%.1f" % num
                    if str.length > 5
                        str = str.insert(-6,',')
                    end #if
                    return str
                end #commify                
            end # SIP_draftsman
        end # SIP_structures
    end # Extensions
end # Sketchup
