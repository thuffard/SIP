module TLH_Structures_LLC
    module SIP_structures
        # SIP_wall class used to draw eave walls
        class SIP_wall < SIP_object
            attr_reader :exterior_layer, :interior_layer
            def post_initialize(opts) # **
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
            end # post_initialize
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
                "Eave Wall"
            end # default_definition
            #------------------------------------------------------
            def add_faces(width,height,thickness)
                #add exterior face
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [width,0,0]
                pts[2] = [width,0,height]
                pts[3] = [0,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                face.layer = SIP_tools.add_layer("1 - Walls - Exterior")
                SIP_painter.add_materials(face,"ex_wall",true)
                    
                #add interior face
                pts[0] = [0,thickness,0]
                pts[1] = [width,thickness,0]
                pts[2] = [width,thickness,height]
                pts[3] = [0,thickness,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                face.layer = SIP_tools.add_layer("1 - Walls - Interior")
                SIP_painter.add_materials(face,"in_wall",true)
                
                #add side left
                pts[0] = [width,0,0]
                pts[1] = [width,thickness,0]
                pts[2] = [width,thickness,height]
                pts[3] = [width,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "left side"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)
                
                #add side right
                pts[0] = [0,0,0]
                pts[1] = [0,thickness,0]
                pts[2] = [0,thickness,height]
                pts[3] = [0,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "right side"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)
                
                #add top
                pts[0] = [0,0,height]
                pts[1] = [0,thickness,height]
                pts[2] = [width,thickness,height]
                pts[3] = [width,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "top"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)
                
                #add bottom
                pts[0] = [0,0,0]
                pts[1] = [0,thickness,0]
                pts[2] = [width,thickness,0]
                pts[3] = [width,0,0]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "bottom"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)
            end # add_faces
            #------------------------------------------------------
            def default_exterior_layer
                @exterior_layer = "1 - Walls - Exterior"
            end # default_exterior_layer
            #------------------------------------------------------
            def default_interior_layer
                @interior_layer = "1 - Walls - Interior"
            end # default_interior_layer
            #------------------------------------------------------
            def exterior_layer
                @exterior_layer
            end # exterior_layer
            #------------------------------------------------------
            def exterior_layer=(layer_name)
                @exterior_layer = layer_name
            end # exterior_layer=
            #------------------------------------------------------
            def interior_layer
                @interior_layer
            end # interior_layer
            #------------------------------------------------------
            def interior_layer=(layer_name)
                @interior_layer = layer_name
            end #interior_layer=
            #------------------------------------------------------
            def fill_with_panels!(default_panel_width)
                #add SIP panels
                puts("Default Panel Width: #{default_panel_width}")
                if default_panel_width == "8ft"
                    if height <= EIGHT_FOOT_PANEL
                        vSIP_width = TWENTY_FOUR_FOOT_PANEL
                        vSIP_spacing = TWENTY_FOUR_FOOT_PANEL+GAP
                        number_of_vert_chases = 6
                    else
                        vSIP_width = EIGHT_FOOT_PANEL
                        vSIP_spacing = STANDARD_SPACING
                        number_of_vert_chases = 2
                    end # if
                    default_chase_spacing = 48
                else
                    vSIP_width = FOUR_FOOT_PANEL
                    vSIP_spacing = FOUR_FOOT_PANEL + GAP
                    default_chase_spacing = 24
                    number_of_vert_chases = 1
                end # if
                denom = (vSIP_spacing)/12
                number_of_panels = SIP_tools.panels_in(width/12,denom)
                whole_panels = number_of_panels[0]
                fractional_panel = number_of_panels[1] # panel width in feet
                if fractional_panel < FRACTIONAL_MIN
                    fractional_panel = 0
                end # if
                panel_number = 0
                # insert the first whole panel with chases and spline                
                if whole_panels > 0 then
                    #add panel
                    panel = SIP_builder.insert_object(SIP_panel,"SIP",vSIP_width,height,thickness,0,0,0,0,0,0,entities_in_object)

                    # add vertical echases starting a 2' from edge
                    chase_count = 0
                    while chase_count < number_of_vert_chases
                        center = Geom::Point3d.new(chase_count*default_chase_spacing+CHASE_V1_OFFSET,thickness/2,0)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")
                        chase_count += 1
                    end # while
                    #add block splines
                    lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-2*TWO_BY_THICKNESS,BS_THICKNESS,thickness-1,vSIP_spacing+BS_OFFSET,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,entities_in_object)
                    panel_number += 1
                end # if
                #insert subsequent whole panels with chases and splines
                while panel_number < whole_panels
                    #add  panel
                    new_panel = SIP_builder.add_panel_next_to_current(panel,"Right",vSIP_width)
                    panel = new_panel

                    # add vertical echases starting a 2' from edge
                    chase_count = 0
                    while chase_count < number_of_vert_chases
                        center = Geom::Point3d.new(panel_number*vSIP_spacing+chase_count*default_chase_spacing+CHASE_V1_OFFSET,thickness/2,0)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")
                        chase_count += 1
                    end # while

                    lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-2*TWO_BY_THICKNESS,BS_THICKNESS,thickness-1,((panel_number+1)*vSIP_spacing)+BS_OFFSET,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,entities_in_object)
                    panel_number +=1
                end # while

                # insert last fractional panel and chases 
                if fractional_panel >= FRACTIONAL_MIN
                    if whole_panels > 0
                        panel = SIP_builder.add_panel_next_to_current(panel,"Right",fractional_panel*12)
                    elsif whole_panels == 0
                        panel = SIP_builder.insert_object(SIP_panel,"SIP",fractional_panel*12,height,thickness,0,0,0,0,0,0,entities_in_object)
                    end # if
                    # add vertical echase in middle of fractional panels
                    number_of_vert_chases = panel.width.divmod(default_chase_spacing).first
                    puts("Number of vertical chases: #{number_of_vert_chases}")
                    chase_count = 0
                    initial_offset = panel.width/(number_of_vert_chases + 1)
                    chase_spacing = initial_offset
                    while chase_count < number_of_vert_chases
                        center = Geom::Point3d.new(panel_number*vSIP_spacing+initial_offset+chase_count*chase_spacing,thickness/2,0)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:-height,orientation:VERTICAL,type:"Vertical Chase")
                        chase_count += 1
                    end # while
                elsif # ERROR MESSAGE
                    UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                end #if

                # add horizontal echases
                center = Geom::Point3d.new(0,thickness/2,CHASE_OUTLET_HEIGHT)
                chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Horizontal Chase")
                center = Geom::Point3d.new(0,thickness/2,CHASE_SWITCH_HEIGHT)
                chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Horizontal Chase")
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
        end # SIP_wall
    end # SIP_structures
end # TLH_Structures_LLC