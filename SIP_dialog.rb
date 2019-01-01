# Copyright 2018 TLH Structures LLC
# Licensed under TLH Structures LLC

require 'sketchup.rb'
require 'SIPnew/SIP_add_wall.rb'
require 'SIPnew/SIP_utils.rb'


#--------------------------------------
#--------------------------------------
#--------------------------------------

module Sketchup
    module Extensions
        module SIP_structures
            def self.main_with_license
                # Performing a license check before executing the extension's commands.
                # The extension id is kept as a local variable as constants and
                # class/instance variables are too easy to tamper with.
                #ext_id = 'TLHTrial'
                #license = Sketchup::Licensing.get_extension_license(ext_id)
                #unless license.licensed?
                #   UI::messagebox('Could not obtain a valid license.')
                #    return
                #end
        
                # If license is ok then normal execution will proceed:
                # Add
            end
            unless file_loaded?(__FILE__)
                # Menus and toolbars are always visible, regardless of the extension's
                # license state. This is to avoid confusing for the user. This require
                # the commands themselves to have a license check. As seen in the example
                # above, it's recommended to provide a message back to the user.

                # setup SIP Structures plugin menu
                SKETCHUP_CONSOLE.show
                plugins_menu = UI.menu("Plugins")
                menu = plugins_menu.add_submenu("New SIP Structures")
                menu.add_item("Add SIP Wall") {
                    SIP_add_wall.new_wall_dialog
                }
                file_loaded(__FILE__)
            end

            # Fetching a license here so that it will be checked by SketchUp during
            # startup. This will include the extension in the dialog that warns about
            # missing licenses.
            #ext_id = 'TLHTrial'
            #ext_lic = Sketchup::Licensing.get_extension_license(ext_id)
            #--------------------------------------
            # Reload extension by running this method from the Ruby Console:
            # Example::SIP_structures.reload
            def self.reload
                SIP_utils.reload(self)
            end # reload
        end # module SIP_structures
    end # module Extensions
end # SketchUp
