require 'sketchup.rb'
require 'SIPnew/SIP_tools.rb'
module Sketchup
    module Extensions
        module SIP_structures
            module SIP_bs_temp
                def self.add_BS(parent, definition, instance, length, width, thickness, x, y, z)
                    #add a group to the parent group
                    group = parent.add_group
                    group_entities = group.entities
                
                    #add skin 1
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+width,y,z]
                    pts[2] = [x+width,y,z+length]
                    pts[3] = [x,y,z+length]
                    face = SIP_tools.add_face(group_entities,pts,"skin",false)
                    
                    #add skin 2
                    pts[0] = [x,y+thickness,z]
                    pts[1] = [x+width,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x,y+thickness,z+length]
                    face = SIP_tools.add_face(group_entities,pts,"skin",true)
                    
                    #add side right
                    pts[0] = [x+width,y,z]
                    pts[1] = [x+width,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x+width,y,z+length]
                    face = SIP_tools.add_face(group_entities,pts,"foam",false)
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x,y+thickness,z+length]
                    pts[3] = [x,y,z+length]
                    face = SIP_tools.add_face(group_entities,pts,"foam",false)
                    
                    #add side top
                    pts[0] = [x,y,z+length]
                    pts[1] = [x,y+thickness,z+length]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x+width,y,z+length]
                    face = SIP_tools.add_face(group_entities,pts,"foam",false)
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z]
                    pts[3] = [x+width,y,z]
                    face = SIP_tools.add_face(group_entities,pts,"foam",false)
                    
                    #make group into a component
                    component = group.to_component
                    component.layer = SIP_tools.add_layer("5 - PanFraming")
                    component.name = instance
                    name = component.definition.name = definition
                    return component
                end # add_bs

                def self.add_bs_by_points(parent, definition, instance, pts, thickness)
                    #UI.messagebox("#{self}")
                    #add a group to the parent group
                    group = parent.add_group
                    group_entities = group.entities
                    
                    #add skin 1
                    face = SIP_tools.add_face(group_entities,pts,"skin",false)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    while pt_count < pts.count
                        pts2[pt_count] = [pts[pt_count].x, pts[pt_count].y+thickness,pts[pt_count].z]
                        pt_count +=1
                    end # while
                    face = SIP_tools.add_face(group_entities,pts2,"skin",true)
                    
                    #add sides
                    side_count = 0
                    side_pts = []
                    while side_count < pts.count
                        side_pts[0] = pts[side_count]
                        side_pts[1] = pts2[side_count]
                        if side_count == (pts.count-1)
                            side_pts[2] = pts2[0]
                            side_pts[3] = pts[0]
                        elsif
                            side_pts[2] = pts2[side_count+1]
                            side_pts[3] = pts[side_count+1]
                        end
                        face = SIP_tools.add_face(group_entities,side_pts,"foam",false)
                        side_count +=1
                    end # while
                    
                    #make group into a component
                    component = group.to_component
                    component.layer = SIP_tools.add_layer("5 - PanFraming")
                    component.name = instance
                    name = component.definition.name = definition
                    return component
                end # add_bs_by_points
                #--------------------------------------
                def self.rotate(component,x,y,z,radians,rotate_pt)
                    vector = Geom::Vector3d.new(x,y,z)
                    rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                    if component.is_a?(Sketchup::ComponentInstance)
                        component.transform! rotation_transformation
                    end # if
                    return component
                end #rotate
                #--------------------------------------
            end # SIP_bs
        end # SIP_structures
    end # Extensions
end # Sketchup