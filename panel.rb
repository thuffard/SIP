# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_panel < SIP_object
                attr_reader #layer:
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "5 - Panels - Walls"
                end
                #------------------------------------------------------
                def default_definition
                    "Panel"
                end # default_definition
                #------------------------------------------------------
                def add_panel_faces(width,height,thickness)
                    #defaul insertion point
                    x = 0
                    y = 0
                    z = 0
                    
                    #add exterior face
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+width,y,z]
                    pts[2] = [x+width,y,z+height]
                    pts[3] = [x,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_utils.add_materials(face,"skin",true)
                        
                    #add interior face
                    pts[0] = [x,y-thickness,z]
                    pts[1] = [x+width,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x,y-thickness,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_utils.add_materials(face,"skin",false)
                    
                    #add side right
                    pts[0] = [x+width,y,z]
                    pts[1] = [x+width,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x+width,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    SIP_utils.add_materials(face,"foam",false)
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y-thickness,z]
                    pts[2] = [x,y-thickness,z+height]
                    pts[3] = [x,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    SIP_utils.add_materials(face,"side_wall",false)
                    
                    #add side top
                    pts[0] = [x,y,z+height]
                    pts[1] = [x,y-thickness,z+height]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x+width,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    SIP_utils.add_materials(face,"side_wall",false)
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z]
                    pts[3] = [x+width,y,z]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    SIP_utils.add_materials(face,"side_wall",false)
                end # add_panel_faces
                #------------------------------------------------------
                def add_2x_faces_by_points(parent, pts, thickness)
                    face = entities_in_object.add_face pts
                    SIP_utils.add_materials(face,"2x_wood",false)
                    face.pushpull(-thickness,false)
                    return face
                end # add_2x_by_points
                #------------------------------------------------------
                def rotate!(x,y,z,radians,rotate_pt)
                    vector = Geom::Vector3d.new(x,y,z)
                    rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                    @object.transform! rotation_transformation
                end #rotate
                #------------------------------------------------------
=begin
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
=end
            end # SIP_panel
        end # SIP_structures
    end # Extensions
end # Sketchup