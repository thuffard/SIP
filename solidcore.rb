module TLH_Structures_LLC
    module SIP_structures
        # SIP_solidcore class used to draw solid core walls
        class SIP_solidcore < SIP_object
            #------------------------------------------------------
            def default_layer
                "2 - Building Element - Walls"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Wall"
            end # default_definition
            #------------------------------------------------------
            def default_type
                "Solid Core Wall"
            end # default_type
            #------------------------------------------------------
            def add_faces(width, height, thickness)
                draw_rectangular_faces(width, height, thickness,
                    "1 - Walls - Exterior", "ex_wall",
                    "1 - Walls - Interior", "in_wall")
            end # add_faces
            #------------------------------------------------------
            def fill_with_panels!
                #add SIP panels
                vSIP_width = FOUR_FOOT_PANEL
                vSIP_spacing = FOUR_FOOT_PANEL+GAP
                denom = (vSIP_spacing)/12
                number_of_panels = SIP_tools.panels_in(width/12,denom)
                whole_panels = number_of_panels[0]
                fractional_panel = number_of_panels[1]
                if fractional_panel < FRACTIONAL_MIN
                    fractional_panel = 0
                end # if
                panel_number = 0
                if whole_panels > 0 then
                    # add panel
                    panel = SIP_builder.insert_object(SIP_panel,"SIP",vSIP_width,height,thickness,0,0,0,0,0,0,entities_in_object)

                    # add vertical echase @ 2'
                    center = Geom::Point3d.new(vSIP_width/2,thickness/2,0)
                    chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")
                    # add 2x surface splines
                    lumber = SIP_builder.insert_object(SIP_2x,"Surface Spline",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,TWO_BY_SIX_WIDTH,vSIP_spacing+TWO_BY_SIX_OFFSET,SKIN_THICKNESS+TWO_BY_THICKNESS,TWO_BY_THICKNESS,90,270,0,entities_in_object)

                    lumber = SIP_builder.insert_object(SIP_2x,"Surface Spline",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,TWO_BY_SIX_WIDTH,vSIP_spacing+TWO_BY_SIX_OFFSET,thickness-SKIN_THICKNESS,TWO_BY_THICKNESS,90,270,0,entities_in_object)

                    panel_number += 1
                end # if
                while panel_number < whole_panels
                    # add  panel
                    new_panel = SIP_builder.add_panel_next_to_current(panel,"Right",vSIP_width)
                    panel = new_panel

                    # add vertical echases @ 2'
                    center = Geom::Point3d.new(panel_number*vSIP_spacing+vSIP_width/2,thickness/2,0)
                    chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")

                    # add 2x surface splines
                    lumber = SIP_builder.insert_object(SIP_2x,"Surface Spline",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,TWO_BY_SIX_WIDTH,((panel_number+1)*vSIP_spacing)+TWO_BY_SIX_OFFSET,SKIN_THICKNESS+TWO_BY_THICKNESS,TWO_BY_THICKNESS,90,270,0,entities_in_object)

                    lumber = SIP_builder.insert_object(SIP_2x,"Surface Spline",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,TWO_BY_SIX_WIDTH,((panel_number+1)*vSIP_spacing)+TWO_BY_SIX_OFFSET,thickness-SKIN_THICKNESS,TWO_BY_THICKNESS,90,270,0,entities_in_object)

                    panel_number +=1
                end # while
                if fractional_panel >= FRACTIONAL_MIN
                    if whole_panels > 0
                        panel = SIP_builder.add_panel_next_to_current(panel,"Right",fractional_panel*12)
                    elsif whole_panels == 0
                        panel = SIP_builder.insert_object(SIP_panel,"SIP",fractional_panel*12,height,thickness,0,0,0,0,0,0,entities_in_object)
                    end # if
                    # add vertical echase in middle of fractional panels
                    center = Geom::Point3d.new(panel_number*vSIP_spacing+fractional_panel*12/2,thickness/2,0)
                    chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")
                elsif # ERROR MESSAGE
                    UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                end #if

                # add horizontal echases
                add_horizontal_chases(width, thickness)
            end # fill_with_panels
            #------------------------------------------------------
            def add_bottom_plate!
                lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,TWO_BY_THICKNESS,thickness-1,0,SKIN_THICKNESS,0,0,0,0,entities_in_object)
            end # add_bottom_plate
            #------------------------------------------------------
            def add_top_plate!
                lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,TWO_BY_THICKNESS,thickness-1,0,SKIN_THICKNESS,height-TWO_BY_THICKNESS,0,0,0,entities_in_object)
            end # add_top_plate
            #------------------------------------------------------
            def add_end_cap_right!
                lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,thickness-1,width,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,entities_in_object)
            end # add_end_cap_right
            #------------------------------------------------------
            def add_end_cap_left!
                lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,thickness-1,TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,entities_in_object)
            end # add_end_cap_left
        end # SIP_solidcore
    end # SIP_structures
end # TLH_Structures_LLC
