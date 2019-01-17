# Copyright 2018 TLH Structures LLC
# Licensed under TLH Structures LLC

require 'sketchup.rb'
require 'SIPnew/SIP_designer.rb'
require 'SIPnew/SIP_builder.rb'
require 'SIPnew/SIP_tools.rb'
require 'SIPnew/SIP_window_installer.rb'
require 'SIPnew/SIP_door_installer.rb'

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
            end # self.main_with_license
            unless file_loaded?(__FILE__)
                # Menus and toolbars are always visible, regardless of the extension's
                # license state. This is to avoid confusing for the user. This require
                # the commands themselves to have a license check. As seen in the example
                # above, it's recommended to provide a message back to the user.

                # setup SIP Structures plugin menu
                SKETCHUP_CONSOLE.show
                plugins_menu = UI.menu("Plugins")
                menu = plugins_menu.add_submenu("New SIP Structures")
                menu.add_item("Add SIP Eave Wall") {
                    SIP_designer.new_eave_wall_dialog
                }
                menu.add_item("Add SIP Gable Wall") {
                    SIP_designer.new_gable_wall_dialog
                }
                menu.add_item("Add SIP Roof") {
                    SIP_designer.new_roof_dialog
                }
                menu.add_item("Add Window") {
                    SIP_window_installer.new_window_dialog
                }
                menu.add_item("Add Door") {
                    SIP_door_installer.new_door_dialog
                }
                menu.add_item("Flip Objects in Wall") {
                    SIP_builder.flip_all_in_wall
                }
                menu.add_item("Test") {
                    SIP_designer.test_dialog
                }
                menu.add_item("Adjust Next Panel") {
                    SIP_designer.adjust_next_panel
                }
                menu.add_item("Take Off") {
                    SIP_designer.take_off
                }
                menu.add_item("Change Attributes") {
                    SIP_designer.change_attributes
                }
                menu.add_item("Display Object Information") {
                    SIP_tools.display_object_information(nil)
                }
                file_loaded(__FILE__)
            end # unless
        end # module SIP_structures
    end # module Extensions
end # SketchUp
