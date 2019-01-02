require 'sketchup.rb'
require 'SIPnew/SIP_utils.rb'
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
                        wall_edge = entities.add_line start_pt,end_pt
                    end # if
                    return wall_edge
                end # line_selction
                #------------------------------------------------------
                def self.wall_prompt(wall_length_default)
                    prompts = ["Wall Length (inches):","Wall Height (inches):",  "Wall Thickness:","Side of House:"]
                    defaults = [wall_length_default,120.0, "6 1/2''","Top"]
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
                    model = Sketchup.active_model
                    selections = model.selection
                    wall_edge = self.line_selection(selections)
                    entities = model.active_entities
                    
                    # If an edge is selected, draw a wall 
                    if wall_edge.is_a?(Sketchup::Edge)
                        wall_length = wall_edge.length.to_inch
                        
                        input = self.wall_prompt(wall_length)
                        wall_length = input[0]
                        wall_height = input[1]
                        wall_thickness = input[2]
                        side_of_house = input[3]
                        
                        vertices = SIP_utils.points(input[3],wall_edge)
                        insertion_point = vertices[0]

                        # start an undo-able session
                        model.start_operation('Add Wall', true)

                        # add wall
                        wall = SIP_wall.new(type:"Wall")
                        puts("Exterior layer name: #{wall.exterior_layer}")
                        wall.new_wall(wall_length,wall_height,wall_thickness)
                        SIP_utils.orient_wall_to_house(wall,side_of_house,insertion_point)
                        self.add_stuff(wall)
                        
                        # end an undo-able session
                        model.commit_operation
                    end # if
                end # new_dialog
                #------------------------------------------------------
                def self.add_stuff(wall)
                    #get a handle to the components inside the wall
                    wall_component = wall.wall_instance
                    entities_inside_wall = wall_component.definition.entities
                    
                    #insertion point
                    x = 0
                    y = -wall.thickness
                    z = 0

                    #add SIP panels
                    if wall.height < 96.0
                        vSIP_width = 288.0
                        vSIP_spacing = 288.125
                    elsif
                        vSIP_width = 96.0
                        vSIP_spacing = 96.125
                    end # if
                    denom = (vSIP_spacing)/12
                    number_of_panels = SIP_utils.panels_in(wall.width/12,denom)
                    whole_panels = number_of_panels[0]
                    fractional_panel = number_of_panels[1]
                    if fractional_panel < 0.25
                        fractional_panel = 0
                    end # if
                    panel_number = 0
                    while panel_number < whole_panels
                        panel = SIP_panel.new("SIP")
                        panel.new_sip_panel(entities_inside_wall,vSIP_width,wall.height,wall.thickness,x+(panel_number*vSIP_spacing),y,z)

                        #add block splines
                        lumber = SIP_bs.new("Wall Spline")
                        lumber.new_bs(entities_inside_wall,wall.height-3,3,wall.thickness-1,x+(((panel_number+1)*vSIP_spacing)-1.4375),y+0.5,z+1.5)

                        panel_number +=1
                    end # while
                    if fractional_panel >= 0.25
                        panel = SIP_panel.new("SIP")
                        panel.new_sip_panel(entities_inside_wall,fractional_panel*12,wall.height,wall.thickness,x+(whole_panels*vSIP_spacing),y,z)
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                    
                    #add PanFraming
                    #add bottom plate
                    lumber = SIP_2x.new("Bottom Plate")
                    lumber.new_2x(entities_inside_wall,wall.width,1.5,wall.thickness-1.0,x,y+0.5,z)

                    #add top plate
                    lumber = SIP_2x.new("Top Plate")
                    lumber.new_2x(entities_inside_wall,wall.width,1.5,wall.thickness-1.0,x,y+0.5,wall.height-1.5)

                    #add end caps - start
                    lumber_pts = []
                    lumber_pts[0] = [x+1.5,y+(wall.thickness-0.5),z+1.5]
                    lumber_pts[1] = [x+1.5+wall.height-3,y+(wall.thickness-0.5),z+1.5]
                    lumber_pts[2] = [x+1.5+wall.height-3,y+(wall.thickness-0.5),z+3]
                    lumber_pts[3] = [x+1.5,y+(wall.thickness-0.5),z+3]

                    lumber = SIP_2x.new("End Cap")
                    lumber.new_2x_by_pts(entities_inside_wall,lumber_pts,wall.thickness-1.0)
                    rotate_pt = [x+1.5,y+(wall.thickness-0.5),z+1.5]
                    lumber.rotate!(0,1,0,-90.degrees,rotate_pt)
                    
                    width = wall.width
                    thickness = wall.thickness
                    height = wall.height

                    #add end caps - end
                    lumber_pts = []
                    lumber_pts[0] = [x+wall.width-1.5,y+(wall.thickness-0.5),z+1.5]
                    lumber_pts[1] = [x+wall.width-1.5-(wall.height-3),y+(wall.thickness-0.5),z+1.5]
                    lumber_pts[2] = [x+wall.width-1.5-(wall.height-3),y+(wall.thickness-0.5),z+3]
                    lumber_pts[3] = [x+wall.width-1.5,y+(wall.thickness-0.5),z+3]

                    lumber = SIP_2x.new("End Cap")
                    lumber.new_2x_by_pts(entities_inside_wall,lumber_pts,-(wall.thickness-1.0))
                    rotate_pt = [x+wall.width-1.5,y+(wall.thickness-0.5),z+1.5]
                    lumber.rotate!(0,1,0,90.degrees,rotate_pt)
                    # Move panel to the insertion point and rotate to orient
                end # add_sip_panel
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup
