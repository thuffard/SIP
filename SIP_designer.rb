require 'sketchup.rb'
require 'SIPnew/SIP_object.rb'
require 'SIPnew/wall.rb'
require 'SIPnew/gable.rb'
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
                end # if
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
                def group_by_walls(faces)
                    result = []
                    queue = faces
                  
                    # Uses a queue to remove utilized faces
                    until queue.empty?
                      curr = queue.pop
                      same = get_connected_faces_on_plane(curr)
                      result << Wall.new(same)
                      queue -= same
                    end
                    result
                  end
                  
                #------------------------------------------------------
                # Return list of connected faces that have the same plane
                def get_connected_faces_on_plane(face)
                    result = {}
                    queue = [face]
                    until queue.empty?
                        curr = queue.pop
                        next if result.key? curr
                        result[curr] = curr
                        same = get_connected_faces(curr).select { |x| same_plane?(curr, x) }
                        same.each do |f|
                        queue << f
                        end
                    end
                    result.keys
                end
                
                # Return list of faces that share the same edges
                def get_connected_faces(face)
                    edges = face.loops.map(&:edges).flatten.uniq
                    edges.map(&:faces).flatten.uniq - [face]
                end
                
                # True if a and b share the same plane
                def same_plane?(a, b)
                    a.plane[1..-1].zip(b.plane[1..-1]).select do |x, y|
                    (x - y).abs > 0.001
                    end.empty?
                end
                  
                  
                #------------------------------------------------------
                def self.test_dialog
                    self.temp
=begin                
                    mesh = Geom::PolygonMesh.new
                    points = []
                    points[0] = Geom::Point3d.new(0, 1, 2)
                    points[1] = Geom::Point3d.new(1, 0, 2)
                    points[2] = Geom::Point3d.new(2, 0, 1)
                    polygon_index = mesh.add_polygon(points)

                    points = []
                    points[0] = Geom::Point3d.new(5, 1, 2)
                    points[1] = Geom::Point3d.new(3, 0, 2)
                    points[2] = Geom::Point3d.new(8, 0, 1)
                    polygon_index = mesh.add_polygon(points)

                    # Create a new group that we will populate with the mesh.
                    group = Sketchup.active_model.entities.add_group
                    material = Sketchup.active_model.materials.add('green')
                    smooth_flags = Geom::PolygonMesh::NO_SMOOTH_OR_HIDE
                    face_count = group.entities.add_faces_from_mesh(mesh, smooth_flags)
                    puts("#{face_count} faces added")
=end
                end
                #------------------------------------------------------
                def self.temp
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    SIP_tools.start_undo("Adding Components to a New Wall",true)
                    wall_elements = entities.add_group(selections)
                    wall_component = wall_elements.to_component
                    wall_component.name = "Complex Wall"#prompt[0]
                    wall_component.definition.name = "Wall"
                    wall_component.set_attribute("attributes","type","Complex Wall")#prompt[0])
                    wall_component.set_attribute("attributes","definition","Wall")
                        puts("Creating Complex Wall") #{prompt[0]}")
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
                    closest = SIP_tools.closets_two_points(exterior_faces[0],exterior_faces[1])
                    connection = SIP_tools.combine_wall_faces(closest,exterior_faces[0],exterior_faces[1])
                    mesh = Geom::PolygonMesh.new
                    polygon_index = mesh.add_polygon(connection)
                    puts("Connection Polygon: #{polygon_index}")
                    
                    points = []
                    point_count = 0
                    exterior_faces.each {|face|
                        edges = face.outer_loop.edges
                        edges.each {|edge| 
                            points[point_count] = edge.start.position
                            puts("          Adding a point to mesh: #{edge.start.position}")
                            point_count += 1
                        } # each
                        polygon_index = mesh.add_polygon(points)
                        puts("Adding Polygon: #{polygon_index}")
                        points = []
                        point_count = 0
                    } # each
                    # Create a new group that we will populate with the mesh.
                    
                    #polygon_index = mesh.add_polygon(points) 
                    group = Sketchup.active_model.entities.add_group
                    #material = Sketchup.active_model.materials.add('green')
                    smooth_flags = Geom::PolygonMesh::NO_SMOOTH_OR_HIDE
                    face_count = group.entities.add_faces_from_mesh(mesh, smooth_flags)
                    puts("#{face_count} faces added")

                    #wall.add_faces(width,height,thickness)
                    SIP_tools.stop_undo
            end #test_dialog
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
