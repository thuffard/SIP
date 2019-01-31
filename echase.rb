module Sketchup
    module Extensions
        module SIP_structures
            #SIP_chase class represents all electrical chases in the model
            class SIP_echase
                attr_reader :center,:definition,:type,:length,:family,:object,:orientation,:parent
                #------------------------------------------------------
                def initialize(**opts)
                    @center = opts[:center]
                    @length = opts[:length]
                    @orientation = opts[:orientation]
                    @family = opts[:family]
                    @parent = opts[:parent] || default_parent
                    @layer = opts[:layer] || default_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                    if @object.nil?
                        object = @family.add_group
                        @object = object.to_component
                        @object.layer = SIP_tools.add_layer(layer)
                        @object.definition.name = definition
                        @object.name = type
                        @object.set_attribute SIP_DICTIONARY, TYPE, type
                        @object.set_attribute SIP_DICTIONARY, DEFINITION, definition
                        
                        puts("Added: #{@object.get_attribute(SIP_DICTIONARY,DEFINITION)}:type:#{@object.get_attribute(SIP_DICTIONARY,TYPE)}")
                        puts("***********************************************")
                    else
                        @object = opts[:object]
                    end # if
                    if @orientation == HORIZONTAL
                        normal = Geom::Vector3d.new 1,0,0
                    elsif @orientation == VERTICAL
                        normal = Geom::Vector3d.new 0,0,1
                    elsif @orientation == CHASE_IN_ROOF
                        normal = Geom::Vector3d.new 0,1,0
                    end #if
                    normal.normalize!
                    entities_in_object = @object.definition.entities
                    edges = entities_in_object.add_circle @center, normal, CHASE_RADIUS 
                    face = entities_in_object.add_face edges
                    face.set_attribute SIP_DICTIONARY, TYPE, "chase"
                    SIP_painter.add_materials(face,"echase",true)   
                    face.pushpull(-length)
                end # initialize
                #------------------------------------------------------
                def default_length

                end # default_length
                #------------------------------------------------------
                def layer
                    @layer
                end # layer
                #------------------------------------------------------
                def default_layer
                    "4 - Electrical Chases"
                end # default_layer
                #------------------------------------------------------
                def default_definition
                    "eChase"
                end # default_definition
                #------------------------------------------------------
                def default_type
                    "eChase"
                end # default_definition
                #------------------------------------------------------
                def parent
                    @parent
                end # parent
                #------------------------------------------------------
                def default_parent
                    if @object.nil?
                        @parent = Sketchup.active_model
                    elsif @object.parent.is_a?(Sketchup::ComponentDefinition)
                        model = Sketchup.active_model
                        entities = model.entities
                        entities = entities.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                        entities = entities.select {|entity| entity.definition.name == @object.parent.name}
                        @parent = entities.first
                        #puts("Parent Name: #{@parent.definition.name}")
                    end # if
                    return @parent
                end # default_parent            
            end # SIP_echase
        end # SIP_structures
    end # Extensions
end # Sketchup