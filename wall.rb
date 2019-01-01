# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_wall
                def initialize(type)
                    @type = type
                end
                #------------------------------------------------------
                def default_type
                    "Wall"
                end
                #------------------------------------------------------
                def type
                    @type
                end # type
                #------------------------------------------------------
                def wall_instance
                    @wall_instance
                end
                #------------------------------------------------------
                def new_wall(length,height,thickness)
                    #get model information & create base group
                    model = Sketchup.active_model
                    layers = model.layers
                    entities = model.active_entities
                    group = entities.add_group
                    group_entities = group.entities
                    wall_group = group_entities.add_group
                    @wall_instance = wall_group.to_component
                    parent = @wall_instance.definition.entities
                    add_wall_faces(parent,length,height,thickness)
                    return @wall_instance
                end
                #------------------------------------------------------
                def add_wall_faces(parent,length, height, thickness)
                    #defaul insertion point
                    x = 0
                    y = -thickness
                    z = 0
                    
                    #add exterior walls
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+length,y,z]
                    pts[2] = [x+length,y,z+height]
                    pts[3] = [x,y,z+height]
                    face = SIP_utilities.add_face(parent,pts,"ex_wall",false)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Exterior")
                        
                    #add interior walls
                    pts[0] = [x,y+thickness,z]
                    pts[1] = [x+length,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z+height]
                    pts[3] = [x,y+thickness,z+height]
                    face = SIP_utilities.add_face(parent,pts,"in_wall",true)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Interior")
                    
                    #add side right
                    pts[0] = [x+length,y,z]
                    pts[1] = [x+length,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z+height]
                    pts[3] = [x+length,y,z+height]
                    face = SIP_utilities.add_face(parent,pts,"side_wall",false)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Right")
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x,y+thickness,z+height]
                    pts[3] = [x,y,z+height]
                    face = SIP_utilities.add_face(parent,pts,"side_wall",false)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Left")
                    
                    #add side top
                    pts[0] = [x,y,z+height]
                    pts[1] = [x,y+thickness,z+height]
                    pts[2] = [x+length,y+thickness,z+height]
                    pts[3] = [x+length,y,z+height]
                    face = SIP_utilities.add_face(parent,pts,"side_wall",false)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Top")
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z]
                    pts[3] = [x+length,y,z]
                    face = SIP_utilities.add_face(parent,pts,"side_wall",false)
                    face.layer = SIP_utilities.add_layer("1 - Walls - Bottom")
                end # add_wall
                #------------------------------------------------------
                def height
                    height = @wall_instance.bounds.depth
                    return height
            
                end # height
                #------------------------------------------------------
                def width
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@wall_instance.bounds.width).nil?
                        width = @wall_instance.bounds.width
                    else
                        width = @wall_instance.bounds.height
                    end # if
                    return width
                end # width
                #------------------------------------------------------
                def thickness
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@wall_instance.bounds.width).nil?
                        depth = @wall_instance.bounds.height
                    else
                        depth = @wall_instance.bounds.width
                    end # if
                    return depth
                end # thickness
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup