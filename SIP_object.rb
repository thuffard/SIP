# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_object
                attr_reader :type,:object
                def initialize(**opts)
                    @type = opts[:type]
                    @object = opts[:object]
                    post_initialize(opts)
                end # initialize
                #------------------------------------------------------
                def display_dictionaries
                    if @object.AttributeDictionaries.count == 0
                        puts("THERE ARE NOT DICTIONARIES FOR THIS SIP_OBJECT")
                    else
                        puts("Attribute Dictionary Names:")
                        @object.attribute_dictionaries {|dictionary| puts(dictionary.name)}
                    end # if
                end
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup