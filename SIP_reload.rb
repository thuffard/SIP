 module SIP  
        # Reload extension by running this method from the Ruby Console:
    # Example::SIP_utils.reload
    def self.reload(from = nil)
        if from == nil
            from = self
        end # if

        SKETCHUP_CONSOLE.clear
        original_verbose = $VERBOSE
        $VERBOSE = nil
        pattern = File.join(__dir__, '**/*.rb')
        reloaded = Dir.glob(pattern).each { |file|
            #puts("File: #{file}")
            # Cannot use `Sketchup.load` because its an alias for `Sketchup.require`.
            load file
        }.size
        puts("Finished - Reloaded #{reloaded} files with #{from}.reload")
        ensure
            $VERBOSE = original_verbose

    end # reload 
end #SIP