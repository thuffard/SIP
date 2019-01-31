module Sketchup
    module Extensions
        module SIP_structures
            class Takeoff_object
                attr_reader :item, :takeoff_quantity
            
                def initialize(**opts)
                    @item = opts[:item]
                    @takeoff_quantity = opts[:takeoff_quantity]
                end
            
                def ==(other)
                    self.class === other and
                    other.item == @item and
                    other.takeoff_quantity == @takeoff_quantity
                end
            
                alias eql? ==
            
                def hash
                    @item.hash ^ @takeoff_quantity.hash # XOR
                end # hash

            end # Takeoff_object
        end # SIP_structures
    end # Extensions
end # Sketchup
