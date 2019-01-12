require 'sketchup.rb'
require 'SIPnew/SIP_object.rb'
require 'SIPnew/wall.rb'
require 'SIPnew/gable.rb'
require 'SIPnew/roof.rb'
require 'SIPnew/panel.rb'
require 'SIPnew/2x.rb'
require 'SIPnew/bs.rb'
require 'SIPnew/insulbeam.rb'
require 'SIPnew/SIP_tools.rb'
require 'SIPnew/SIP_builder.rb'
require 'SIPnew/SIP_window_installer.rb'
require 'SIPnew/SIP_door_installer.rb'
require 'SIPnew/SIP_reload.rb'

require 'enumerator'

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
                    prompts = ["Roof Thickness:","Eave Overhang (inches):","Right Rake Overhang (inches)","Left Rake Overhang (inches)"]
                    defaults = ["10 1/4''",12.0,12.0,12.0]
                    list = ["6 1/2''|8 1/4''|10 1/4''|12 1/4''","","",""]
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
                def self.test_dialog
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    # If a face is selected, draw a roof 
                    if selections.single_object? && (selections[0].is_a?(Sketchup::Face))
                        roof_face = selections[0]
                        roof_corners = SIP_tools.corners(selections)
                        puts("Roof Face Corners:")
                        SIP_tools.display_points_array(roof_corners)
                        eave = SIP_tools.min_points(roof_corners,nil)
                        ridge = SIP_tools.max_points(roof_corners,nil)

                        eave = SIP_tools.min_points(roof_corners,SIP_tools.roof_quadrant(eave,ridge))
                        ridge = SIP_tools.max_points(roof_corners,SIP_tools.roof_quadrant(eave,ridge))
                        puts("Eave:")
                        SIP_tools.display_points_array(eave)
                        puts("Ridge:")
                        SIP_tools.display_points_array(ridge)
                        pitch = SIP_tools.pitch(eave,ridge)
                        puts("Roof pitch: #{pitch.inch}:12''")

                        input = self.gable_roof_prompt

                        if input == false
                            puts("Process canceled by user!")
                        else
                        
                            thickness = input[0]
                            eave_overhang = input[1]
                            right_rake_overhang = input[2]
                            left_rake_overhang = input[3]
                            
                            # add roof
                            SIP_builder.draw_gable_roof(thickness,eave_overhang,right_rake_overhang,left_rake_overhang,eave,ridge,pitch) 
                        end # if
                    end # if
                end # test_dialog
               #------------------------------------------------------
                def self.combine_wall_faces
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    SIP_tools.start_undo("Adding Components to a New Wall",true)
                    wall_elements = entities.add_group(selections)
                    wall_component = wall_elements.to_component
                    wall_component.name = "Complex Wall"
                    wall_component.definition.name = "Wall"
                    wall_component.set_attribute("attributes","type","Complex Wall")
                    wall_component.set_attribute("attributes","definition","Wall")
                        puts("Creating Complex Wall")
                        new_wall = SIP_wall.new(type:"Complex Wall",object:wall_component)
                    new_wall.entities_in_object.each {|entity|
                        if entity.get_attribute("attributes","definition") == "Wall"
                            entity.explode
                        end # if
                    } # each
                    exterior_faces = new_wall.entities_in_object.select {|entity|
                        entity.get_attribute("attributes","type") == "exterior"
                    } # each
                    puts("Found #{exterior_faces.count} exterior faces")

                    exterior_faces.sort! {|faceA,faceB|
                        if SIP_tools.highest_x?(faceA) > SIP_tools.highest_x?(faceB)
                            puts("return 1")
                            1
                        else
                            puts("return 1")
                            -1
                        end # if
                    }

                    mesh = Geom::PolygonMesh.new
                    face_count = 1
                    while face_count < exterior_faces.count
                        closest = SIP_tools.closets_two_points(exterior_faces[face_count-1],exterior_faces[face_count])
                        connection = SIP_tools.connection_face(closest,exterior_faces[face_count-1],exterior_faces[face_count])
                        polygon_index = mesh.add_polygon(connection)
                        puts("Connection Polygon: #{polygon_index}")
                        face_count += 1
                    end # while
                    
                    points = []
                    point_count = 0
                    exterior_faces.each {|face|
                        vertices = face.outer_loop.vertices
                        vertices.each {|point| 
                            points[point_count] = point.position
                            puts("          Adding a point to mesh: #{point.position}")
                            point_count += 1
                        } # each
                        polygon_index = mesh.add_polygon(points)
                        puts("Adding Polygon: #{polygon_index}")
                        points = []
                        point_count = 0
                    } # each
                    # Create a new group that we will populate with the mesh.
                    
                    new_face = new_wall.entities_in_object.add_group#Sketchup.active_model.active_entities.add_group 
                    smooth_flags = Geom::PolygonMesh::NO_SMOOTH_OR_HIDE
                    new_face.entities.add_faces_from_mesh(mesh, smooth_flags)
                    puts("Found #{new_face.entities.count} faces in New_Face")
                    faces = new_face.entities.select {|entity|entity.is_a?(Sketchup::Face)}
                    edges = []
                    edge_count = 0
                    faces.each {|face|
                        face.edges.each {|edge|
                            if edge.faces.count > 1
                                puts("Face edges: #{edge.faces.count}")
                                edges[edge_count] = edge
                                edge_count += 1
                            end #if
                        }
                    }
                    edges.uniq!
                    edges.each {|edge| edge.erase!}

                    #wall.add_faces(width,height,thickness)
                    SIP_tools.stop_undo
                end # combine_wall_faces
                #------------------------------------------------------
                def self.adjust_next_panel
                    selections = SIP_tools.get_selection
                    selections = selections.select {|entity| entity.get_attribute("attributes","definition")=="SIP"}
                    if selections.count == 2
                        #UI.messagebox("Found two")
                        
                        primary = SIP_panel.new(object:selections[0])
                        target = SIP_panel.new(object:selections[1])
                        origin_pt = target.object.parent.insertion_point
                    
                        #puts("Left most for Primary: #{primary.left_most}")
                        puts("Right most for Primary: #{primary.right_most}")

                        puts("Left most for Target: #{target.left_most}")
                        #puts("Right most for Target: #{target.right_most}")
                        if target.left_most.distance(origin_pt) > primary.left_most.distance(origin_pt)
                            target_pt = target.left_most.to_a
                            primary_pt = primary.right_most.to_a
                            push = Math.hypot(SIP_tools.x_distance_2pts(target_pt,primary_pt),SIP_tools.y_distance_2pts(target_pt,primary_pt)) + 0.125
                            faces = target.entities_in_object.select {|entity| entity.get_attribute("attributes","type") == "left side"}
                            face = faces[0]
                            SIP_tools.start_undo("Shrink Panel",true)
                            face.pushpull(push)
                            SIP_tools.stop_undo
                        elsif target.right_most.distance(origin_pt) > primary.left_most.distance(origin_pt)
                            target_pt = target.right_most.to_a
                            primary_pt = primary.left_most.to_a
                            push = Math.hypot(SIP_tools.x_distance_2pts(target_pt,primary_pt),SIP_tools.y_distance_2pts(target_pt,primary_pt)) + 0.125
                            faces = target.entities_in_object.select {|entity| entity.get_attribute("attributes","type") == "right side"}
                            face = faces[0]
                            SIP_tools.start_undo("Shrink Panel",true)
                            face.pushpull(push)
                            SIP_tools.stop_undo
                        end #if
                    else 
                        UI.messagebox("ERROR MESSAGE: PLEASE SELECT 2 PANELS.  THE SECOND PANEL SELECTED WILL BE TRUNCATED AT THE END OF THE FIRST.  DIRECTION WILL BE IMPLIED, IF POSSIBLE")
                    end #if

                end #test_dialog
                #------------------------------------------------------
                def self.set_attribute_prompt(selection)
                    type = selection.get_attribute("attributes","type","not set")
                    definition = selection.get_attribute("attributes","definition","not set")
                    prompts = ["Dictionary Name:",  "Type Attribute:","Definition Attribute:","Apply to:"]
                    defaults = ["attributes",type,definition,"All"]
                    list = ["attributes", "", "","All|One-by-One"]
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
                                selection.delete_attribute(prompt[0],"type")
                            else
                                selection.set_attribute(prompt[0],"type",prompt[1])
                            end #if
                            if prompt[2] == "not set"
                                puts("Delete definition: #{prompt[2]}")
                                selection.delete_attribute(prompt[0],"definition")
                            else
                                selection.set_attribute(prompt[0],"definition",prompt[2])
                            end #if
                        elsif prompt[3] = "All"
                            if prompt[1] == "not set"
                                puts("Delete type: #{prompt[1]}")
                                selection.delete_attribute(prompt[0],"type")
                            else
                                selection.set_attribute(prompt[0],"type",prompt[1])
                            end #if
                            if prompt[2] == "not set"
                                puts("Delete definition: #{prompt[2]}")
                                selection.delete_attribute(prompt[0],"definition")
                            else
                                selection.set_attribute(prompt[0],"definition",prompt[2])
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
                    spline55_lf = 0
                    spline925_lf = 0
                    insulbeam_lf = 0
                    selections.each {|entity|
                        if entity.is_a?(Sketchup::ComponentInstance)
                            case entity.name 
                            when "Wall MOS","Eave Wall","Gable Wall"
                                walls_count += 1
                                walls = entity.definition.entities
                                walls.each {|new_object|
                                    if new_object.is_a?(Sketchup::ComponentInstance)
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
                            when "Roof"
                                roof_count += 1
                                roofs = entity.definition.entities
                                roofs.each {|new_object|
                                    if new_object.is_a?(Sketchup::ComponentInstance)
                                        case new_object.name
                                            when "Roof"
                                                roof_panels +=1
                                                #puts("#{new_object.definition.name}-Volume: #{new_object.volume/144/12}")
                                                roof_area = roof_area + (new_object.volume/10.25/144)
                                            when "End Cap","Bottom_Plate","Top_Plate","Buck"
                                                #puts("#{new_object.definition.name} length: #{new_object.volume/(9.25*1.5)/12}")
                                                twobyten_lf = twobyten_lf + new_object.volume/(9.25*1.5)/12
                                            when "Roof Spline"
                                                spline925_lf = spline925_lf + new_object.volume/(9.25*3)/12
                                        end # case
                                    end # if
                                } # each
                            when "Floor MOS"
                                floor_count += 1
                                floors = entity.definition.entities
                                floors.each {|new_object|
                                    if new_object.is_a?(Sketchup::ComponentInstance)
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
                                       end # case
                                    end # if
                                } # each
                            end # if
                        end # case
                    } # each
                    if wall_panels > 0 
                        puts("Wall Area = #{wall_area} in #{wall_panels} panels in #{walls_count} walls.  Average SF: #{wall_area/wall_panels}") 
                    end
                    if roof_panels > 0 
                        puts("Roof Area = #{roof_area} in #{roof_panels} panels in #{roof_count} roofs.  Average SF: #{roof_area/roof_panels}") 
                    end
                    if floor_panels > 0 
                        puts("Floor Area = #{floor_area} in #{floor_panels} panels in #{floor_count} floors.  Average SF: #{floor_area/floor_panels}") 
                    end
                    
                    puts("#{self.commify(twobysix_lf)} of 2x6.")
                    puts("#{self.commify(twobyten_lf)} of 2x10.")
                    puts("#{self.commify(spline55_lf)} of 5 1/2'' BS.")
                    puts("#{self.commify(spline925_lf)} of 9 1/4'' BS.")
                    puts("#{self.commify(insulbeam_lf)} of 11 1/4'' insulbeam.")
                end # take_off
                #------------------------------------------------------
                def self.commify(num)
                    str = "%.1f" % num
                    if str.length > 6
                        str = str.insert(-7,',')
                    end #if
                    return str
                end #commify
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
            end # SIP_designer
        end # SIP_structures
    end # Extensions
end # Sketchup
