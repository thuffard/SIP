require 'sketchup.rb'
module SIP
    # Reload extension by running this method from the Ruby Console:
    # SIP.reload
    def self.reload
        SKETCHUP_CONSOLE.clear
        original_verbose = $VERBOSE
        $VERBOSE = nil
        pattern = File.join(__dir__, '**/*.rb')
        reloaded = Dir.glob(pattern).each { |file|
            #puts("File: #{file}")
            # Cannot use `Sketchup.load` because its an alias for `Sketchup.require`.
            load file
        }.size
        puts("Finished - Reloaded #{reloaded} files")
        ensure
            $VERBOSE = original_verbose

    end # reload 
end # SIP





