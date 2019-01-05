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
                    SIP_tools.display_insertion_point(new_object.object)
                    puts("At lower left corner: #{new_object.lower_left_corner}")
                    return new_object
                end #insert_object
               #------------------------------------------------------
                def self.orient_wall_to_house(wall,orientation,vertex)
                    wall_component = wall.object
                    move_transformation = Geom::Transformation.new(vertex)
                    wall_component.move! move_transformation
                    case orientation
                        when "Right"
                            vector = Geom::Vector3d.new(0, 0, 1)
                            angle = 270.degrees # Rotate 270
                            rotation_transformation = Geom::Transformation.rotation(vertex, vector, angle)
                            if wall_component.is_a?(Sketchup::ComponentInstance)
                                wall_component.transform! rotation_transformation
                            end # if
                        when "Left"
                            vector = Geom::Vector3d.new(0, 0, 1)
                            angle = 90.degrees # Rotate 90
                            rotation_transformation = Geom::Transformation.rotation(vertex, vector, angle)
                            if wall_component.is_a?(Sketchup::ComponentInstance)
                                wall_component.transform! rotation_transformation
                            end # if
                        when "Bottom"
                            vector = Geom::Vector3d.new(0, 0, 1)
                            angle = 180.degrees # Rotate 180
                            rotation_transformation = Geom::Transformation.rotation(vertex, vector, angle)
                            if wall_component.is_a?(Sketchup::ComponentInstance)
                                wall_component.transform! rotation_transformation
                            end # if
                    end # case
                end #orient_wall_to_house
                #------------------------------------------------------
                def self.add_panel_next_to_current(panel,direction,new_panel_width)
                    #add panel
                    new_panel = SIP_builder.insert_object(SIP_panel,"SIP",new_panel_width,panel.height,panel.thickness,0,0,0,0,panel.object.parent.entities)

                    if direction == "Right"
                        puts("Move right")
                        move_by = [panel.current_location.x+panel.width+0.125,0,0]
                    else
                        puts("Move left")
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
            end # SIP_builder
        end # SIP_structures
    end # Extensions
end # Sketchup
