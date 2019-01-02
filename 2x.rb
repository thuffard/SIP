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
                def add_2x_faces(length,thickness,width,x,y,z) 
                    #add side bottom
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x,y+width,z]
                    pts[2] = [x+length,y+width,z]
                    pts[3] = [x+length,y,z]
                    
                    face = entities_in_object.add_face pts
                    SIP_utils.add_materials(face,"2x_wood",false)
                    face.pushpull(-thickness,false)
                    return face                    
                end #add_2x_faces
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
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup