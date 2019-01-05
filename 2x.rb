# SIP_2x class used framing lumber
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_2x < SIP_object
                attr_reader #layer:
                def post_initialize(**opts)
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "5 - PanFraming"
                end
                #------------------------------------------------------
                def default_definition
                    "SC2x"
                end # default_definition
               #------------------------------------------------------
                def add_faces(length,thickness,width)
=begin
                    #add side bottom
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    
                    face = entities_in_object.add_face pts
                    SIP_tools.add_materials(face,"2x_wood",false)
                    face.pushpull(-thickness,false)
=end

                    #add exterior face
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [length,0,0]
                    pts[2] = [length,0,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    SIP_tools.add_materials(face,"2x_wood",true)
                        
                    #add interior face
                    pts[0] = [0,width,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [0,width,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side right
                    pts[0] = [length,0,0]
                    pts[1] = [length,width,0]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side left
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [0,width,thickness]
                    pts[3] = [0,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side top
                    pts[0] = [0,0,thickness]
                    pts[1] = [0,width,thickness]
                    pts[2] = [length,width,thickness]
                    pts[3] = [length,0,thickness]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    SIP_tools.add_materials(face,"2x_wood",false)
                    
                    #add side bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,0]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    SIP_tools.add_materials(face,"2x_wood",false)

                    return face                    
                end #add_2x_faces
                #------------------------------------------------------
                def add_2x_faces_by_points(parent, pts, thickness)
                    face = entities_in_object.add_face pts
                    SIP_tools.add_materials(face,"2x_wood",false)
                    face.pushpull(-thickness,false)
                    return face
                end # add_2x_by_points                
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup