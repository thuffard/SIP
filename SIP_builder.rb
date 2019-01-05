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

module SIP_builder
                    #------------------------------------------------------
                    def add_8ft_wide_next_to_current(panel,direction)
                        puts("Definition: #{panel.object.definition.insertion_point}")
                        new = SIP_panel.new(parent: entities_in_object, type:"SIP",layer:"5 - Panels - Walls")
                        new.add_panel_faces(96.0,panel.height,panel.thickness)
                        right = panel.right.first
                        left = panel.left.first
                        puts("Right: #{right}")
                        puts("Left: #{left}")
                        if direction == "Right"
                            puts("Move right")
                            move_by = [left[0]-96.125,0,0]
                        else
                            puts("Move left")
                            move_by = [(right[0]+panel.width+0.125),0,0]
                        end # if
                        move_transformation = Geom::Transformation.new(move_by)
                        new.object.move! move_transformation
                        
                        return new
                    end #add_8ft_wide_next_to_current
    
    
end # SIP_builder
end # SIP_structures
end # Extensions
end # Sketchup
