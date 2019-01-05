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
                    #add side bottom
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [0,width,]
                    pts[2] = [length,width,0]
                    pts[3] = [length,0,0]
                    
                    face = entities_in_object.add_face pts
                    SIP_tools.add_materials(face,"2x_wood",false)
                    face.pushpull(-thickness,false)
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