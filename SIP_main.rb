# Copyright 2018 TLH Structures LLC
# Licensed under TLH Structures LLC

require 'sketchup.rb'
require 'enumerator'

# constants
require 'SIP/SIP_constants.rb'
# base class
require 'SIP/SIP_object.rb'
# sub classes of base class
require 'SIP/wall.rb'
require 'SIP/gable.rb'
require 'SIP/roof.rb'
require 'SIP/panel.rb'
require 'SIP/2x.rb'
require 'SIP/bs.rb'
require 'SIP/insulbeam.rb'
require 'SIP/glulam.rb'
require 'SIP/post.rb'
require 'SIP/window.rb'
require 'SIP/door.rb'
require 'SIP/prompt_list.rb'
require 'SIP/echase.rb'
require 'SIP/takeoff_object.rb'
# modules
require 'SIP/SIP_tools.rb'
require 'SIP/SIP_builder.rb'
require 'SIP/SIP_designer.rb'
require 'SIP/SIP_window_installer.rb'
require 'SIP/SIP_door_installer.rb'
require 'SIP/SIP_carpenter.rb'
require 'SIP/SIP_painter.rb'
require 'SIP/SIP_draftsman.rb'
require 'SIP/SIP_reload.rb'

#--------------------------------------
module TLH_Structures_LLC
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

                # show Ruby Console during debug
                SKETCHUP_CONSOLE.show
                # setup SIP Structures plugin menu
                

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
                menu.add_item("Add SIP Floor") {
                    SIP_designer.new_floor_dialog
                }
                menu.add_item("Add Window") {
                    SIP_window_installer.new_window_dialog
                }
                menu.add_item("Add Door") {
                    SIP_door_installer.new_door_dialog
                }
                menu.add_item("Add Ridge Beam") {
                    SIP_designer.new_beam_dialog
                }
                menu.add_item("Flip Objects in Wall") {
                    SIP_carpenter.flip_all_in_wall
                }
                menu.add_item("Adjust Next Panel") {
                    SIP_carpenter.adjust_next_panel
                }
                menu.add_item("Change Attributes") {
                    SIP_draftsman.change_attributes
                }
                menu.add_item("Set Model Defaults") {
                    SIP_draftsman.model_prompt
                }
                menu.add_item("Take Off") {
                    SIP_draftsman.take_off
                }
                menu.add_item("Change Attributes") {
                    SIP_draftsman.change_attributes
                }
                menu.add_item("Display Object Information") {
                    SIP_draftsman.display_object_information(nil)
                }
                menu.add_item("Test") {
                    SIP_designer.test_dialog
                }
                file_loaded(__FILE__)
            end # unless
        end # module SIP_structures
end # TLH_Structures_LLC
