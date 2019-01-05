require 'sketchup.rb'
require 'SIPnew/SIP_tools.rb'
require 'SIPnew/SIP_object.rb'
require 'SIPnew/wall.rb'
require 'SIPnew/panel.rb'
require 'SIPnew/2x.rb'
require 'SIPnew/bs.rb'
require 'SIPnew/SIP_reload.rb'
#require 'SIPnew/SIP_panel.rb'
#require 'SIPnew/SIP_2x.rb'
require 'SIPnew/SIP_insulbeam.rb'
#require 'SIPnew/SIP_bs.rb'

module Sketchup
    module Extensions
        module SIP_structures
            module SIP_add_wall
                #------------------------------------------------------
                def self.line_selection(selections)
                    if selections.single_object? && (selections[0].is_a?(Sketchup::Edge))
                        wall_edge = selections[0]
                        puts("Single Wall Edge: #{wall_edge}")
                    elsif
                        # manage possible multiple edge selections
                        segment_count = 0
                        edge_count = 0
                        x_pts = []
                        y_pts = []
                        z_pts = []

                        while segment_count < selections.count
                            wall_edge = selections[segment_count]
                            if (wall_edge.is_a?(Sketchup::Edge))
                                if (edge_count > 0) && (z_pts[0] ==  wall_edge.start.position.z)
                                    x_pts[edge_count] = wall_edge.start.position.x
                                    y_pts[edge_count] = wall_edge.start.position.y
                                    z_pts[edge_count] = wall_edge.start.position.z
                                    edge_count +=1
                                    x_pts[edge_count] = wall_edge.end.position.x
                                    y_pts[edge_count] = wall_edge.end.position.y
                                    z_pts[edge_count] = wall_edge.start.position.z
                                    edge_count +=1
                                elsif edge_count == 0
                                    x_pts[edge_count] = wall_edge.start.position.x
                                    y_pts[edge_count] = wall_edge.start.position.y
                                    z_pts[edge_count] = wall_edge.start.position.z
                                    edge_count +=1
                                    x_pts[edge_count] = wall_edge.end.position.x
                                    y_pts[edge_count] = wall_edge.end.position.y
                                    z_pts[edge_count] = wall_edge.start.position.z
                                    edge_count +=1
                                end # if
                            end # if
                            segment_count +=1
                        end # while
                        x_pts.sort!
                        y_pts.sort!
                        z_pts.sort!
                        if x_pts[0] == x_pts[1]
                            start_pt = [x_pts.first,y_pts.first,z_pts.first]
                            end_pt = [x_pts.first,y_pts.last,z_pts.first]
                        else
                            start_pt = [x_pts.first,y_pts.first,z_pts.first]
                            end_pt = [x_pts.last,y_pts.first,z_pts.first]
                        end # if
                        model = Sketchup.active_model
                        entities = model.active_entities
                        wall_edge = entities.add_line start_pt,end_pt
                        puts("Mutiple Wall Edges: #{wall_edge}")
                    else
                        puts("LOST: #{wall_edge}")
                    end # if
                    
                    return wall_edge
                end # line_selction
                #------------------------------------------------------
                def self.wall_prompt(wall_length_default)
                    prompts = ["Wall Length (inches):","Wall Height (inches):",  "Wall Thickness:","Side of House:"]
                    defaults = [wall_length_default,120.0, "6 1/2''","Bottom"]
                    list = ["", "", "4 1/2''|6 1/2''","Left|Right|Top|Bottom"]
                    input = UI.inputbox(prompts, defaults, list, "Insert SIP Wall")
                    
                    case input[2]
                        when "4 1/2''"
                            input[2] = 4.5
                        when "6 1/2''"
                            input[2] = 6.5
                        when "8 1/4''"
                            input[2] = 8.25
                        else
                            input[2] = 10.25
                    end
                    return input
                end # wall_prompt
                #------------------------------------------------------
                def self.new_wall_dialog
                    selections = SIP_tools.get_selection
                    wall_edge = self.line_selection(selections)
                    
                    # If an edge is selected, draw a wall 
                    if wall_edge.is_a?(Sketchup::Edge)
                        wall_length = wall_edge.length.to_inch
                        
                        input = self.wall_prompt(wall_length)
                        wall_length = input[0]
                        wall_height = input[1]
                        wall_thickness = input[2]
                        side_of_house = input[3]
                        
                        vertices = SIP_tools.points(input[3],wall_edge)
                        insertion_point = vertices[0]

                        # start an undo-able session
                        SIP_tools.start_undo("Add Wall",true)

                        # add wall
                        wall = SIP_wall.new(type:"Wall",layer:"2 - Building Element - Walls")                        
                        wall.add_wall_faces(wall_length,wall_height,wall_thickness)
                        wall.add_bottom_plate!
                        wall.add_top_plate!
                        wall.add_end_cap_right!
                        wall.add_end_cap_left!
                        wall.fill_with_panels!
                        SIP_tools.orient_wall_to_house(wall,side_of_house,insertion_point)

                        # end an undo-able session
                        SIP_tools.stop_undo
                    end # if
                end # new_dialog
                #------------------------------------------------------
                def self.draw_rectangle_dialog
                    selections = SIP_tools.get_selection
                    wall_edge = self.line_selection(selections)
                    
                    # If an edge is selected, draw a wall 
                    if wall_edge.is_a?(Sketchup::Edge)
                        wall_length = wall_edge.length.to_inch
                        
                        input = self.wall_prompt(wall_length)
                        wall_length = input[0]
                        wall_height = input[1]
                        wall_thickness = input[2]
                        side_of_house = input[3]
                        
                        vertices = SIP_tools.points(input[3],wall_edge)
                        insertion_point = vertices[0]

                        # start an undo-able session
                        SIP_tools.start_undo("Add Wall",true)

                        # add wall
                        wall = SIP_wall.new(type:"Wall",layer:"2 - Building Element - Walls")                        
                        wall.add_wall_faces(wall_length,wall_height,wall_thickness)
                        panel = SIP_panel.new(parent:wall.entities_in_object)
                        panel.add_panel_faces(96,wall.height,wall.thickness)
                        wall.add_bottom_plate!
                        wall.add_top_plate!
                        wall.add_end_cap_left!
                        wall.add_end_cap_right!
                        #SIP_tools.orient_wall_to_house(wall,side_of_house,insertion_point)

                        # end an undo-able session
                        SIP_tools.stop_undo
                    end # if                    
                end # draw_rectangle_dialog
                #------------------------------------------------------
                def self.flip_all_in_wall
                    entity = SIP_tools.get_first_selection
                    type = entity.get_attribute("attributes", "type")
                    if type == "Wall"
                        wall =SIP_object.new(type:"Wall",object:entity)                            
                        found_array = wall.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                        point = Geom::Point3d.new(wall.width/2,0,0)
                        tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                        found_array.each {|entity|entity.transform!(tr)}
                    else
                        UI.messagebox("ERROR MESSAGE: THE OBJECT YOU SELECTED NEEDS TO BE A WALL. FOUND: #{type}")
                    end # if                  
                end # flip_all_in_wall
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup
