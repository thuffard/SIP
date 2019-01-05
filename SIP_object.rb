# SIP_object base class
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_object
                attr_reader :type,:layer,:parent,:object,:definition
                def initialize(**opts)
                    @type = opts[:type] || default_type
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition]
                    @parent = opts[:parent]
                    @object = opts[:object]
                    post_initialize(opts)

                    #purge unused definitions to increase speed and improve nameing
                    definitions = Sketchup.active_model.definitions
                    definitions.purge_unused

                    if @parent.nil?
                        model = Sketchup.active_model
                        @parent = model.active_entities
                    end #if
                    if @object.nil?
                        object = @parent.add_group
                        @object = object.to_component
                        @object.definition.name = definition
                        @object.layer = SIP_tools.add_layer(layer)
                        @object.name = type
                        @object.set_attribute "attributes", "type", type
                        puts("Adding a #{type}")
                        SIP_tools.display_insertion_point(@object)
                    end # if
                    
                end # initialize
                #------------------------------------------------------
                def copy(sip_object)
                    copied_object = sip_object.object.copy
                    status = copied_object.make_unique
                    new = SIP_panel.new(parent: entities_in_object, 
                        type:sip_object.type,
                        layer:sip_object.layer,
                        definition:sip_object.definition,
                        object:copied_object)
                        new.object.name = sip_object.type
                    
                    return new
                end # copy          
                #------------------------------------------------------
                def post_initialize(opts)
                    nil
                end
                #------------------------------------------------------
                def default_type
                    "Object"
                end # default_type
                #------------------------------------------------------
                def type
                    @type
                end # type
                #------------------------------------------------------
                def definition
                    @definition
                end # definition
                #------------------------------------------------------
                def default_layer
                    "Layer0"
                end # default_type
                #------------------------------------------------------
                def layer
                    @layer
                end # layer
                #------------------------------------------------------
                def object=(object)
                    @object = object
                end # object
                #------------------------------------------------------
                def object
                    @object
                end # object
                #------------------------------------------------------
                def definition
                    @definition
                end # object
                #------------------------------------------------------
                def display_dictionaries
                    if @object.AttributeDictionaries.count == 0
                        puts("THERE ARE NOT DICTIONARIES FOR THIS SIP_OBJECT")
                        return nil
                    else
                        puts("Attribute Dictionary Names:")
                        return @object.attribute_dictionaries {|dictionary| puts(dictionary.name)}
                    end # if
                end # display_dictionaries
                #------------------------------------------------------
                def top
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.max_points(array,"")
                    return return_value
                end # top
                #------------------------------------------------------
                def bottom
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.min_points(array,"")
                    return return_value
                end # bottom
                #------------------------------------------------------
                def right
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.sort_by_index(array,false,0)
                    max_pt = return_value.last
                    return_value = return_value.select {|point| point[0] == max_pt[0]}
                    return_value = SIP_tools.sort_by_index(return_value,false,2)
                    return return_value
                end # right
                #------------------------------------------------------
                def left
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    array = SIP_tools.vertices_to_array_pts(exterior_pts)
                    return_value = SIP_tools.sort_by_index(array,true,0)
                    max_pt = return_value.last
                    return_value = return_value.select {|point| point[0] == max_pt[0]}
                    return_value = SIP_tools.sort_by_index(return_value,false,2)
                    return return_value
                end # left
                #------------------------------------------------------
                def height
                    return_value = SIP_tools.z_distance_2pts(left.first,left.last)
                    return return_value
                end # height
                #------------------------------------------------------
                def width
                    return_value = SIP_tools.distance_2pts(bottom.first,bottom.last)
                    return return_value
                end # width
                #------------------------------------------------------
                def thickness
                    exterior = find_faces("exterior").first
                    exterior_pts = exterior.vertices
                    exterior_pt = exterior_pts.first

                    interior = find_faces("interior").first
                    return_value = exterior_pt.position.distance_to_plane(interior.plane)
                    return return_value
                end # thickness
                #------------------------------------------------------
                def rotate!(x,y,z,radians,rotate_pt)
                    vector = Geom::Vector3d.new(x,y,z)
                    rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
                    @object.transform! rotation_transformation
                end #rotate
                #------------------------------------------------------
                def find_faces(type)
                    found = entities_in_object.select {|entity| entity.get_attribute("attributes","type") == type}
                    return found
                end # find_faces
                #------------------------------------------------------
                def entities_in_object
                    object.definition.entities
                end # entities_in_object
                
            end # SIP_object
        end # SIP_structures
    end # Extensions
end # Sketchup