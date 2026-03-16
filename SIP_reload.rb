require 'sketchup.rb'
module SIP
    # Reload extension by running this method from the Ruby Console:
    # SIP.reload
    def self.reload
        SKETCHUP_CONSOLE.clear
        original_verbose = $VERBOSE
        $VERBOSE = nil
        pattern = File.join(__dir__, '**/*.rb')
        puts("File location: #{__dir__}")
        reloaded = Dir.glob(pattern).each { |file|
            #puts("File: #{file}")
            # Cannot use `Sketchup.load` because its an alias for `Sketchup.require`.
            load file
        }.size
        puts("Finished - Reloaded #{reloaded} files")
        ensure
            $VERBOSE = original_verbose

    end # reload 
   #------------------------------------------------------
    def self.bevel
        #TLH_Structures_LLC::SIP_structures::
    end # bevel
   #------------------------------------------------------
   def self.takeoff
        TLH_Structures_LLC::SIP_structures::SIP_draftsman.take_off
    end # takeoff
    #------------------------------------------------------
    def self.purchase
        model = Sketchup.active_model
        entities = model.active_entities
        components = entities.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
        roofs = components.select {|entity| entity.get_attribute("SIP_attributes","type") == "Gable Roof"}
        puts("Found: #{roofs.count} roofs")
        roofs.each {|roof|
            pieces = roof.definition.entities.select {|entity| entity.get_attribute("SIP_attributes","definition")=="SC2x"}
            puts("Found: #{pieces.count} end caps")
            pieces.each {|piece|
                lumber = Sketchup::Extensions::SIP_structures::SIP_2x.new(object:piece)
                lumber.purchase_length
            } # each
        } # each
    end # purchase
end # SIP





