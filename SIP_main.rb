# Copyright 2018 TLH Structures LLC
# Licensed under TLH Structures LLC

#$LOAD_PATH << '/usr/local/lib/ruby/gems/3.2.0/gems/roo-2.10.0/lib'

require 'sketchup.rb'
require 'enumerator'
require 'csv'
#require 'roo'

# constants
require 'SIP/SIP_constants.rb'
# UI adapter (decouples designer from concrete SketchUp UI calls)
require 'SIP/SIP_ui.rb'
# base class
require 'SIP/SIP_object.rb'
# sub classes of base class
require 'SIP/wall.rb'
require 'SIP/gable.rb'
require 'SIP/whole_gable_geometry.rb'
require 'SIP/whole_gable.rb'
require 'SIP/roof.rb'
require 'SIP/panel.rb'
require 'SIP/complex_panel.rb'
require 'SIP/complex_wall.rb'
require 'SIP/2x.rb'
require 'SIP/bs.rb'
require 'SIP/ks.rb'
require 'SIP/insulbeam.rb'
require 'SIP/glulam.rb'
require 'SIP/post.rb'
require 'SIP/window.rb'
require 'SIP/door.rb'
require 'SIP/prompt_list.rb'
require 'SIP/echase.rb'
require 'SIP/takeoff_object.rb'
require 'SIP/solidcore.rb'
require 'SIP/solidcore_gable.rb'
require 'SIP/Stick_gable.rb'
require 'SIP/Stick_eave.rb'
require 'SIP/floor.rb'
# modules
require 'SIP/SIP_automate.rb'
require 'SIP/SIP_tools.rb'
require 'SIP/SIP_builder.rb'
require 'SIP/SIP_designer.rb'
require 'SIP/SIP_window_installer.rb'
require 'SIP/SIP_door_installer.rb'
require 'SIP/SIP_carpenter.rb'
require 'SIP/SIP_painter.rb'
require 'SIP/SIP_draftsman.rb'
require 'SIP/SIP_reload.rb'
require 'SIP/SIP_nester.rb'
require 'SIP/SIP_engineering.rb'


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
                menu.add_item("Add SIP Whole Gable Wall (select its face)") {
                    SIP_designer.new_whole_gable_wall_dialog
                }
                menu.add_item("Add SIP Roof") {
                    SIP_designer.new_roof_dialog
                }
                menu.add_item("Add SIP Complex Wall") {
                    SIP_designer.new_complex_wall_dialog
                }
                menu.add_item("Add SIP Floor") {
                    SIP_designer.new_floor_dialog
                }
                menu.add_item("Add Solid Core Eave Wall") {
                    SIP_designer.new_solid_core_eave_wall_dialog
                }
                menu.add_item("Add Solid Core Gable Wall") {
                    SIP_designer.new_solid_core_gable_wall_dialog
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
                menu.add_item("Reverse Order of Panels") {
                    SIP_carpenter.reverse_order_of_panels!
                }
                menu.add_item("Adjust Next Panel") {
                    SIP_carpenter.adjust_next_panel!
                }
                menu.add_item("Move Next Panel") {
                    SIP_carpenter.move_next_panel!
                }
                menu.add_item("Swap Panel Positions") {
                    SIP_carpenter.swap_panel_positions!
                }
                menu.add_item("Change Attributes") {
                    SIP_draftsman.change_attributes
                }
                menu.add_item("Set Model Defaults") {
                    SIP_draftsman.model_prompt
                }
                menu.add_item("Takeoff") {
                    SIP_draftsman.take_off
                }
                menu.add_item("Interior Wall Takeoff") {
                    SIP_designer.interior_wall_takeoff
                }
                menu.add_item("Correct Attributes") {
                    puts("Correcting Attributes")
                    SIP_draftsman.correct_attributes
                }
                menu.add_item("Display Object Information") {
                    SIP_draftsman.display_object_information(nil)
                }
                menu.add_item("Load SIP Help Model") {
                    SIP_draftsman.load_SIP_help
                }
                menu.add_item("Add Stick Gable Wall") {
                    SIP_designer.new_stick_gable_wall_dialog
                }
                menu.add_item("Add Stick Wall") {
                    SIP_designer.new_stick_wall_dialog
                }
                menu.add_item("Bevel Object") {
                    SIP_carpenter.bevel_object
                }
                menu.add_item("Layout Panels") {
                    SIP_designer.layout_panels
                }
                menu.add_item("Gable Structure") {
                    SIP_designer.gable_structure_dialog
                }
                menu.add_item("Box Structure") {
                    SIP_designer.box_structure_dialog
                }
                menu.add_item("Switch Color") {
                    SIP_designer.switch_color
                }
                menu.add_item("Test") {
                    SIP_designer.test_dialog
                }
                menu.add_item("Automate") {
                    SIP_automate.import
                }
                menu.add_item("Generate SIP Nesting Layout") {
                    TLH_Structures_LLC::SIP_structures::SIP_nester.run
                }                
                menu.add_item("Run Engineering Check") {
                    TLH_Structures_LLC::SIP_structures::SIP_engineering.run_check
                }
                file_loaded(__FILE__)
            end # unless
        end # module SIP_structures
end # TLH_Structures_LLC
