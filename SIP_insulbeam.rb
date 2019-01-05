require 'sketchup.rb'
require 'SIPnew/SIP_tools.rb'

module Sketchup
    module Extensions
        module SIP_structures
            module SIP_insulbeam
                def self.add_insulbeam(parent, definition, instance, length, thickness, width, x, y, z)
                    
                    # add beam_group wrapper to parent
                    beam_group = parent.add_group
                            
                    #add a group to the beam_group
                    group = beam_group.entities.add_group
                    group_entities = group.entities
                
                    #add lvl bottom face
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+1.75,z]
                    pts[2] = [x+length,y+1.75,z]
                    pts[3] = [x+length,y,z]
                    face = SIP_tools.add_face(group_entities,pts,"lvl",false)
                    
                    #pull up face to create lvl
                    face.pushpull(-thickness,false)
                    component = group.to_component
                    component.name = "I-Beam LVL - Int"
                    name = component.definition.name = "I-Beam LVL"
                    pieces = []
                    pieces[0] = component

                    # create a copy of lvl and move to the other side of wall
                    pieces[2] = component.copy
                    pieces[2].name = "I-Beam LVL - Ext"
                    name = pieces[2].definition.name = "I-Beam LVL"
                    move_by = [0,width-1.75,0]
                    move_transformation = Geom::Transformation.new(move_by)
                    pieces[2].move! move_transformation

                    # create foam inside face, pushpull, move to center of wall
                    group = beam_group.entities.add_group
                    group_entities = group.entities
                    #group_entities = beam_group.entities
                    
                    pts[0] = [x,y+1.75,z]
                    pts[1] = [x,y+width-1.75,z]
                    pts[2] = [x+length,y+width-1.75,z]
                    pts[3] = [x+length,y+1.75,z]

                    face = SIP_tools.add_face(group_entities,pts,"foam",false)
                    face.pushpull(-thickness,false)
                    component = group.to_component
                    component.name = "I-Beam Foam"
                    name = component.definition.name = "I-Beam Foam"
                    pieces[1] = component

                    # make beam_group a component
                    component = beam_group.to_component
                    component.layer = SIP_tools.add_layer("5 - Engineered Lumber")
                    component.name = instance
                    name = component.definition.name = definition
                    return component
                end # add_insulbeam
                #--------------------------------------
                def self.add_insulbeam_by_points(parent, definition, instance, pts, thickness)
                    #UI.messagebox("#{self}")
                    #add a group to the parent group
                    group = parent.add_group
                    group_entities = group.entities
                    
                    #add skin 1
                    face = SIP_tools.add_face(group_entities,pts,"2x_wood",false)
                    face.pushpull(thickness,false)
                    
                    #make group into a component
                    component = group.to_component
                    component.layer = SIP_tools.add_layer("5 - Engineered Lumber")
                    component.name = instance
                    name = component.definition.name = definition
                    return component
                end # add_2x_by_points
                #--------------------------------------
                def self.rotate(component,x,y,z,radians,rotate_pt)
                    vector = Geom::Vector3d.new(x,y,z)
                    rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                    if component.is_a?(Sketchup::ComponentInstance)
                        component.transform! rotation_transformation
                    end # if
                    return component
                end #rotate
            end # SIP_insulbeam
        end # SIP_structures
    end # Extensions
end # Sketchup
