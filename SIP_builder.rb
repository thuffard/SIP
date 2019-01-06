=begin
require 'SIPnew/SIP_object.rb'
require 'SIPnew/wall.rb'
require 'SIPnew/panel.rb'
require 'SIPnew/2x.rb'
require 'SIPnew/bs.rb'
=end
module Sketchup
    module Extensions
        module SIP_structures
            # object drawing methods
            module SIP_builder
                #------------------------------------------------------
                def self.insert_object(class_type,type,length,width,thickness,x,y,z,degrees_cc,entities_in_object)

                    new_object = class_type.new(parent: entities_in_object, type:type)
                    new_object.add_faces(length,width,thickness)

                    trans_pt = [x,y,z]
                    move_transformation = Geom::Transformation.new(trans_pt)
                    new_object.object.move! move_transformation

                    new_object.rotate!(0,1,0,-degrees_cc.degrees,trans_pt)
                    #SIP_tools.display_insertion_point(new_object.object)
                    #puts("At lower left corner: #{new_object.front_corners_ordered}")
                    return new_object
                end #insert_object
                #------------------------------------------------------
                def self.add_panel_next_to_current(panel,direction,new_panel_width)
                    #add panel
                    new_panel = self.insert_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,0,0,0,0,panel.object.parent.entities)

                    if direction == "Right"
                        move_by = [panel.current_location.x+panel.width+0.125,0,0]
                    else
                        move_by = [-(panel.current_location.x+new_panel.width+0.125),0,0]
                    end # if
                    move_transformation = Geom::Transformation.new(move_by)
                    new_panel.object.move! move_transformation
                    
                    return new_panel
                end #add_panel_next_to_current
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
                #------------------------------------------------------
                def self.draw_eave_wall(side_of_house,wall_length,wall_height,wall_thickness,wall_edge)
                    
                    # start an undo-able session
                    SIP_tools.start_undo("Add Wall",true)

                    # add wall
                    wall = SIP_wall.new(type:"Eave Wall",definition:"Wall",layer:"2 - Building Element - Walls")
                    wall.add_faces(wall_length,wall_height,wall_thickness)
                    wall.add_bottom_plate!
                    wall.add_top_plate!
                    wall.add_end_cap_right!
                    wall.add_end_cap_left!
                    wall.fill_with_panels!

                    # place and rotate wall at insertion point
                    wall_line = SIP_tools.points(side_of_house,wall_edge)
                    insertion_point = wall_line[0]
                    wall_component = wall.object
                    move_transformation = Geom::Transformation.new(insertion_point)
                    wall_component.move! move_transformation

                    vector = Geom::Vector3d.new(0, 0, 1)
                    angle_in_degrees = SIP_tools.angle_to_orient_wall_to_house(side_of_house,wall_edge)                        
                    angle = angle_in_degrees.degrees
                    rotation_transformation = Geom::Transformation.rotation(insertion_point, vector, angle)
                    wall_component.transform! rotation_transformation

                    # end an undo-able session
                    SIP_tools.stop_undo

                end # draw_eave_wall
            end # SIP_builder
        end # SIP_structures
    end # Extensions
end # Sketchup
