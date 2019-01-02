module Sketchup
    module Extensions
        module SIP_structures
            class SIP_bs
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
                def new_bs(parent,length,width,thickness,x,y,z)
                    # add wall_group wrapper to parent
                    lumber_group = parent.add_group
                    lumber_entities = lumber_group.entities

                    add_bs_faces(lumber_entities,length,width,thickness,x,y,z)
                    @lumber_instance = lumber_group.to_component
                    @lumber_instance.layer = SIP_utils.add_layer("5 - PanFraming")
                    @lumber_instance.definition.name=("BS")
                    @lumber_instance.name = (@type)
                    return @lumber_instance
                end
                #------------------------------------------------------
                def add_bs_faces(parent,length,width,thickness,x,y,z) 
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
                    return face                    
                end #add_bs_faces
                #------------------------------------------------------
                def new_bs_by_pts(parent,pts,thickness)
                    # add wall_group wrapper to parent
                    lumber_group = parent.add_group
                    lumber_entities = lumber_group.entities

                    add_bs_faces_by_points(lumber_entities,pts,thickness)
                    @lumber_instance = lumber_group.to_component
                    @lumber_instance.layer = SIP_utils.add_layer("5 - PanFraming")
                    @lumber_instance.definition.name=("BS")
                    @lumber_instance.name = (@type)
                    return @lumber_instance
                end
                #------------------------------------------------------
                def add_bs_faces_by_points(parent,pts,thickness)
                    #add skin 1
                    face = SIP_utils.add_face(parent,pts,"skin",false)
                    
                    #add skin 2
                    pt_count = 0
                    pts2 = []
                    while pt_count < pts.count
                        pts2[pt_count] = [pts[pt_count].x, pts[pt_count].y+thickness,pts[pt_count].z]
                        pt_count +=1
                    end # while
                    face = SIP_utils.add_face(parent,pts2,"skin",true)
                    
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
                        face = SIP_utils.add_face(parent,side_pts,"foam",false)
                        side_count +=1
                    end # while
                    return face
                end # add_bs_by_points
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
                    if thicknesses.index(@lumber_instance.bounds.width).nil?
                        width = @lumber_instance.bounds.width
                    else
                        width = @lumber_instance.bounds.height
                    end # if
                    return width
                end # width
                #------------------------------------------------------
                def thickness
                    thicknesses = [4.5,6.5,8.25]
                    if thicknesses.index(@lumber_instance.bounds.width).nil?
                        depth = @lumber_instance.bounds.height
                    else
                        depth = @lumber_instance.bounds.width
                    end # if
                    return depth
                end # thickness
            end # SIP_bs
        end # SIP_structures
    end # Extensions
end # Sketchup