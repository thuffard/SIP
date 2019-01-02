module Sketchup
    module Extensions
        module SIP_structures
            class SIP_2x
                def initialize(type)
                    @type = type
                end
                #------------------------------------------------------
                def type
                    @type
                end # type
                #------------------------------------------------------
                def lumber_instance
                    @lumber_instance
                end
                #------------------------------------------------------
                def new_2x(parent,length,thickness,width,x,y,z)
                    # add wall_group wrapper to parent
                    lumber_group = parent.add_group
                    lumber_entities = lumber_group.entities

                    add_2x_faces(lumber_entities,length,width,thickness,x,y,z)
                    @lumber_instance = lumber_group.to_component
                    @lumber_instance.layer = SIP_utils.add_layer("5 - PanFraming")
                    @lumber_instance.definition.name=("SC2x")
                    @lumber_instance.name = (@type)
                    return @lumber_instance
                end
                #------------------------------------------------------
                def add_2x_faces(parent,length,width,thickness,x,y,z) 
                    #add side bottom
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+width,z]
                    pts[2] = [x+length,y+width,z]
                    pts[3] = [x+length,y,z]
                    
                    face = SIP_utils.add_face(parent,pts,"2x_wood",false)
                    
                    #pull up face to create 2x
                    face.pushpull(-thickness,false)
                    return face                    
                end #add_2x_faces
                #------------------------------------------------------
                def new_2x_by_pts(parent,pts,thickness)
                    # add wall_group wrapper to parent
                    lumber_group = parent.add_group
                    lumber_entities = lumber_group.entities

                    add_2x_faces_by_points(lumber_entities,pts,thickness)
                    @lumber_instance = lumber_group.to_component
                    @lumber_instance.layer = SIP_utils.add_layer("5 - PanFraming")
                    @lumber_instance.definition.name=("SC2x")
                    @lumber_instance.name = (@type)
                    return @lumber_instance
                end
                #------------------------------------------------------
                def add_2x_faces_by_points(parent, pts, thickness)
                    #add skin 1 and then pushpull
                    face = SIP_utils.add_face(parent,pts,"2x_wood",false)
                    face.pushpull(thickness,false)
                    return face
                end # add_2x_by_points
                #------------------------------------------------------
                def rotate!(x,y,z,radians,rotate_pt)
                    vector = Geom::Vector3d.new(x,y,z)
                    rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                    @lumber_instance.transform! rotation_transformation
                end #rotate
                #------------------------------------------------------
                def height
                    height = @lumber_instance.bounds.depth
                    return height
            
                end # height
                #------------------------------------------------------
                def width
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@wall_instance.bounds.width).nil?
                        width = @lumber_instance.bounds.width
                    else
                        width = @lumber_instance.bounds.height
                    end # if
                    return width
                end # width
                #------------------------------------------------------
                def thickness
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@wall_instance.bounds.width).nil?
                        depth = @lumber_instance.bounds.height
                    else
                        depth = @lumber_instance.bounds.width
                    end # if
                    return depth
                end # thickness
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup