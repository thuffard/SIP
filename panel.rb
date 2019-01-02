# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_panel
                def initialize(type)
                    @type = type
                end
                #------------------------------------------------------
                def type
                    @type
                end # type
                #------------------------------------------------------
                def panel_instance
                    @panel_instance
                end
                #------------------------------------------------------
                def new_sip_panel(parent,length,height,thickness,x,y,z)
                    # add wall_group wrapper to parent
                    panel_group = parent.add_group
                    panel_entities = panel_group.entities

                    add_sip_panel_faces(panel_entities,height,length,thickness,x,y,z)
                    @panel_instance = panel_group.to_component
                    @panel_instance.layer = SIP_utils.add_layer("5 - Panels - Walls")
                    @panel_instance.definition.name=("SIP")
                    @panel_instance.name = (@type)
                    return @panel_instance
                end
                #------------------------------------------------------
                def add_sip_panel_faces(parent,length,width,thickness,x,y,z) 

                    #add skin 1
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+width,y,z]
                    pts[2] = [x+width,y,z+length]
                    pts[3] = [x,y,z+length]
                    face = SIP_utils.add_face(parent,pts,"skin",false)
                    
                    #add skin 2
                    pts[0] = [x,y+thickness,z]
                    pts[1] = [x+width,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x,y+thickness,z+length]
                    face = SIP_utils.add_face(parent,pts,"skin",true)
                    
                    #add side right
                    pts[0] = [x+width,y,z]
                    pts[1] = [x+width,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x+width,y,z+length]
                    face = SIP_utils.add_face(parent,pts,"foam",false)
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x,y+thickness,z+length]
                    pts[3] = [x,y,z+length]
                    face = SIP_utils.add_face(parent,pts,"foam",false)
                    
                    #add side top
                    pts[0] = [x,y,z+length]
                    pts[1] = [x,y+thickness,z+length]
                    pts[2] = [x+width,y+thickness,z+length]
                    pts[3] = [x+width,y,z+length]
                    face = SIP_utils.add_face(parent,pts,"foam",false)
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x+width,y+thickness,z]
                    pts[3] = [x+width,y,z]
                    face = SIP_utils.add_face(parent,pts,"foam",false)
                end # add_sip_panel_faces
                #------------------------------------------------------
                def height
                    height = @panel_instance.bounds.depth
                    return height
            
                end # height
                #------------------------------------------------------
                def width
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@panel_instance.bounds.width).nil?
                        width = @panel_instance.bounds.width
                    else
                        width = @panel_instance.bounds.height
                    end # if
                    return width
                end # width
                #------------------------------------------------------
                def thickness
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@panel_instance.bounds.width).nil?
                        depth = @panel_instance.bounds.height
                    else
                        depth = @panel_instance.bounds.width
                    end # if
                    return depth
                end # thickness
            end # SIP_panel
        end # SIP_structures
    end # Extensions
end # Sketchup