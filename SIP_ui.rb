module TLH_Structures_LLC
    module SIP_structures
        # Thin adapter isolating SIP_designer from the concrete SketchUp UI layer.
        # To swap the underlying dialog mechanism (e.g. UI::HtmlDialog),
        # change only the method bodies here — callers need not change at all.
        module SIP_ui
            # Show an input dialog and return the array of values, or false if cancelled.
            def self.inputbox(prompts, defaults, list, title)
                UI.inputbox(prompts, defaults, list, title)
            end

            # Show an error message to the user.
            def self.error(message)
                UI.messagebox(message)
            end
        end # SIP_ui
    end # SIP_structures
end # TLH_Structures_LLC
