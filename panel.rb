# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_panel < SIP_object
                attr_reader #layer:
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "5 - Panels - Walls"
                end # default_layer
                #------------------------------------------------------
                def default_type
                    "SIP"
                end # default_definition
                #------------------------------------------------------
                def default_definition
                    "SIP"
                end # default_definition
                #------------------------------------------------------
                def add_faces(width,height,thickness)
                    #add exterior face

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [width,0,0]
                    pts[2] = [width,0,height]
                    pts[3] = [0,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_tools.add_materials(face,"skin",true)
                        
                    #add interior face
                    pts[0] = [0,thickness,0]
                    pts[1] = [width,thickness,0]
                    pts[2] = [width,thickness,height]
                    pts[3] = [0,thickness,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_tools.add_materials(face,"skin",false)
                    
                    #add side right
                    pts[0] = [width,0,0]
                    pts[1] = [width,thickness,0]
                    pts[2] = [width,thickness,height]
                    pts[3] = [width,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    SIP_tools.add_materials(face,"foam",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [0,thickness,height]
                    pts[3] = [0,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    SIP_tools.add_materials(face,"foam",false)
                    
                    #add side top
                    pts[0] = [0,0,height]
                    pts[1] = [0,thickness,height]
                    pts[2] = [width,thickness,height]
                    pts[3] = [width,0,height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    SIP_tools.add_materials(face,"foam",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [width,thickness,0]
                    pts[3] = [width,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    SIP_tools.add_materials(face,"foam",false)
                end # add_panel_faces
                #------------------------------------------------------
                def add_panel_faces_by_points(parent, pts, thickness)
                    face = entities_in_object.add_face pts
                    SIP_tools.add_materials(face,"2x_wood",false)
                    face.pushpull(thickness,false)
                    return face
                end # add_2x_by_points
            end # SIP_panel
        end # SIP_structures
    end # Extensions
end # Sketchup