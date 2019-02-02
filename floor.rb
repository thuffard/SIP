module TLH_Structures_LLC
    module SIP_structures
        # SIP_floor class represents the floors in the model
        class SIP_floor < SIP_object
            attr_reader :exterior_layer,:interior_layer,:floor,:floor_thickness
            def post_initialize(**opts)
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
                @floor = opts[:floor] || default_floor 
                @floor_thickness = opts[:floor_thickness] #|| default_floor_thickness
                puts("Initializing Floor Thickness: #{@floor_thickness.inch}") if DEBUG
        
                #set eave, ridge & pitch
                floor_corners = SIP_tools.corners(@floor)
                if parent.is_a?(Sketchup::ComponentInstance)
                    trans = parent.transformation
                    floor_corners.each {|point| point.transform! trans}
                end # if

                floor_corners = SIP_tools.sort_by_index(floor_corners,false,2)

                if floor_corners.count == 4
                    @eave = [floor_corners[0],floor_corners[1]]
                    @ridge = [floor_corners[2],floor_corners[3]]
                elsif floor_corners.count == 3
                    UI.messagebox("ERROR MESSAGE#{self}: THREE CORNER FLOOR FACE WAS FOUND.  PANELS AND LUMBER MUST BE INSERTED MANUALLY")
                elsif floor_corners.count > 4
                    UI.messagebox("ERROR MESSAGE#{self}: FLOOR HAS MORE THAT FOUR CORNERS.  PANELS AND LUMBER MUST BE INSERTED MANUALLY")
                end #if

            end # post_initialize
            #------------------------------------------------------
            def default_layer
                "2 - Building Element - Roofs"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Roof"
            end # default_definition
            #------------------------------------------------------
            def default_type
                "Gable Roof"
            end # default_definition
            #------------------------------------------------------
            def floor
                @floor
            end # floor
            #------------------------------------------------------
            def default_floor
                faces = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
                @floor = faces.first
                if faces.count == 0
                    raise NotImplementedError
                else
                    return @floor
                end # if
            end # default_floor
            #------------------------------------------------------
            def floor_thickness
                @floor_thickness
            end # floor_thickness
            #------------------------------------------------------
            # SIP_floor class is the only SIP_object subclass to have
            # a thickness instance variable.
            def default_floor_thickness
                points = front_corners_ordered
                front_start_point = points.first 
                back_start_point = back_corners_ordered.first
                return_value = front_start_point.distance(back_start_point)

                return return_value
            end # default_floor_thickness
            #------------------------------------------------------
            # returns the greater of the "exterior" face area and the
            # "interior" face area
            def area
                face_areas = []
                exterior_face = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                interior_face = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
                face_areas[0] = exterior_face.area
                face_areas[1] = interior_face.area

                return face_areas.max
            end # area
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
            def add_faces

                corner_points = corners_ordered(INTERIOR_FACE)

                if points.count == 4
                    # add floor top
                    floor_top_pts = []

                    floor_top_pts[0] = corner_points[0]
                    floor_top_pts[1] = corner_points[1]
                    floor_top_pts[2] = corner_points[2]
                    floor_top_pts[3] = corner_points[3]
                    
                    face = entities_in_object.add_face floor_top_pts
                    face.set_attribute SIP_DICTIONARY, TYPE, INTERIOR_FACE
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"in_floor",true)

                    # add floor bottom
                    floor_bottom_pts = []

                    floor_bottom_pts[0] = [corner_points[0].position.x,corner_points[0].position.y,corner_points[0].position.z+floor_thickness]
                    floor_bottom_pts[1] = [corner_points[1].position.x,corner_points[1].position.y,corner_points[1].position.z+floor_thickness]
                    floor_bottom_pts[2] = [corner_points[2].position.x,corner_points[2].position.y,corner_points[2].position.z+floor_thickness]
                    floor_bottom_pts[3] = [corner_points[3].position.x,corner_points[3].position.y,corner_points[3].position.z+floor_thickness]

                    face = entities_in_object.add_face floor_bottom_pts
                    face.set_attribute SIP_DICTIONARY, TYPE, EXTERIOR_FACE
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"ex_floor",true)


                    # add side 1
                    pts = []
                    pts[0] = floor_top_pts[0]
                    pts[1] = floor_top_pts[1]
                    pts[2] = floor_bottom_pts[1]
                    pts[3] = floor_bottom_pts[0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"side_floor",true)
                    
                    # add side 2
                    pts[0] = floor_top_pts[0]
                    pts[1] = floor_top_pts[3]
                    pts[2] = floor_bottom_pts[3]
                    pts[3] = floor_bottom_pts[0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"side_floor",true)

                    # add side 3
                    pts[0] = floor_top_pts[1]
                    pts[1] = floor_top_pts[2]
                    pts[2] = floor_bottom_pts[2]
                    pts[3] = floor_bottom_pts[1]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"side_floor",true)

                    # add side 4
                    pts[0] = floor_top_pts[2]
                    pts[1] = floor_top_pts[3]
                    pts[2] = floor_bottom_pts[3]
                    pts[3] = floor_bottom_pts[2]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floor")
                    SIP_painter.add_materials(face,"side_floor",true)
                end # if
            end # add_faces
            #------------------------------------------------------
            def fill_with_panels_vertical!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is square cut
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness)
                    ridge_plumb_opposite = Math.sin(plumb_angle_in_radians)*ridge_plumb_hypot
                    top_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    top_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    ridge_echase_offset = SIP_tools.pitch_opposite(pitch,floor_thickness/2)
                elsif ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0.0
                    ridge_plumb_opposite = 0.0
                    top_plumb_offset = 0.0
                    top_two_by_offset = TWO_BY_THICKNESS
                    ridge_echase_offset = 0.0
                end # if

                if eave_style == PLUMB_CUT
                    bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    bottom_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    eave_echase_offset = SIP_tools.pitch_opposite(pitch,floor_thickness/2)
                elsif eave_style == SQUARE_CUT
                    bottom_plumb_offset = 0.0
                    bottom_two_by_offset = TWO_BY_THICKNESS
                    eave_echase_offset = 0.0
                end # if

                width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot+ridge_overhang_hypot
                bs_height = height-bottom_plumb_offset-bottom_two_by_offset+top_plumb_offset

                if ridge_overhang > 0
                    bs_height = bs_height-top_two_by_offset
                end # if
                bs_y_offset = -eave_overhang_hypot+bottom_plumb_offset+bottom_two_by_offset

                denom_horizontal = (STANDARD_SPACING)/12
                number_of_panels_horizontal = SIP_tools.panels_in(width/12,denom_horizontal)
                whole_panels_horizontal = number_of_panels_horizontal[0]
                fractional_panel_horizontal = number_of_panels_horizontal[1]
                if fractional_panel_horizontal < 0.25
                    fractional_panel_horizontal = 0.0
                end # if

                denom_veritcal = (LONG_SPACING)/12
                number_of_panels_veritcal = SIP_tools.panels_in(height/12,denom_veritcal)
                whole_panels_veritcal = number_of_panels_veritcal[0]
                fractional_panel_veritcal = number_of_panels_veritcal[1]
                puts("Fractional panel vertical: #{fractional_panel_veritcal}")
                puts("Net panel: #{(TWENTY_FOUR_FOOT_PANEL-ridge_plumb_opposite)/12}")
                if fractional_panel_veritcal < 0.25
                    fractional_panel_veritcal = 0.0
                elsif (fractional_panel_veritcal > ((TWENTY_FOUR_FOOT_PANEL-ridge_plumb_opposite)/12)) && (ridge_style == PLUMB_CUT)
                    UI.messagebox("ERROR MESSAGE #{self}: THE RIDGE PANELS WILL NOT BE BEVELED BECAUSE THE BEVEL WOULD MAKE THE PANEL GREATER THAT 24'.")
                    ridge_style = SQUARE_CUT
                end # if
                
                # add SIP panels
                # keep an array of added panels
                panels = []
                row_count = 0
                column_count = 0
                panel_count = 0
                while row_count <= whole_panels_veritcal
                    column_count = 0
                    puts("Row count: #{row_count} of #{whole_panels_veritcal} |.#{fractional_panel_veritcal} rows") if DEBUG
                    puts("Column count: #{column_count} of #{whole_panels_horizontal} |.#{fractional_panel_horizontal} columns") if DEBUG
                    if whole_panels_horizontal > 0
                        # add panel
                        if row_count == whole_panels_veritcal
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",EIGHT_FOOT_PANEL,fractional_panel_veritcal*12,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+LONG_SPACING*row_count,floor_thickness,270,0,0,entities_in_object)
                        else
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",EIGHT_FOOT_PANEL,TWENTY_FOUR_FOOT_PANEL,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+LONG_SPACING*row_count,floor_thickness,270,0,0,entities_in_object)
                        end # if

                        panels[panel_count] = panel

                        # add echases @ 4' OC starting at 2' offset of the panel
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V1_OFFSET,-eave_overhang_hypot+eave_echase_offset,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V2_OFFSET,-eave_overhang_hypot+eave_echase_offset,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
    
                        if row_count == 0
                            # add block splines
                            lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,floor_thickness-1,-left_rake_overhang+STANDARD_SPACING+BS_OFFSET,bs_y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                            # mitre end if needed
                            lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians)if ridge_style == PLUMB_CUT
                            lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians)if eave_style == PLUMB_CUT
                        end # if
                        panel_count += 1
                        column_count += 1
                    end # if
                    while column_count < whole_panels_horizontal
                        # add  panel
                        panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,EIGHT_FOOT_PANEL)
                        panels[panel_count] = panel

                        # add echases @ 4' OC starting at 2' offset of the panel
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V1_OFFSET+((column_count)*STANDARD_SPACING),-eave_overhang_hypot+eave_echase_offset,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V2_OFFSET+((column_count)*STANDARD_SPACING),-eave_overhang_hypot+eave_echase_offset,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")

                        if row_count == 0
                        # add block splines if first pass through
                            lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,floor_thickness-1,-left_rake_overhang+((panel_count+1)*STANDARD_SPACING)+BS_OFFSET,bs_y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                            lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians)if ridge_style == PLUMB_CUT
                            lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians)if eave_style == PLUMB_CUT
                        end # if
                        
                        panel_count += 1
                        column_count += 1
                    end # while
                    if fractional_panel_horizontal >= 0.25
                        # add fractional panel
                        if whole_panels_horizontal > 0 # add a fractional panel to the right (same height).  Multiple columns
                            panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,fractional_panel_horizontal*12)
                        elsif whole_panels_horizontal == 0 # only one column wide so add a factional panel
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,height,floor_thickness,-left_rake_overhang,-eave_overhang_hypot,floor_thickness,270,0,0,entities_in_object)
                        end # if

                        # add echase in center of fractional panel
                        center = Geom::Point3d.new(-left_rake_overhang+panel.width/2+((column_count)*STANDARD_SPACING),-eave_overhang_hypot+eave_echase_offset,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")

                        panels[panel_count] = panel
                        panel_count += 1
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                    row_count += 1
                end # while
                # bevel ends of panels
                total_panels = panels.count
                last_row_of_panels = panels[(total_panels-whole_panels_horizontal-1)..(total_panels-1)]
                puts("Bevel #{last_row_of_panels.count} in the top row out of a total of #{total_panels} panels.")
                first_row_of_panels = panels[0..whole_panels_horizontal]
                if ridge_style == PLUMB_CUT
                    last_row_of_panels.each {|panel|
                        panel.bevel_panel!(TOP_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
                if eave_style == PLUMB_CUT
                    first_row_of_panels.each {|panel|
                        panel.bevel_panel!(BOTTOM_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
            end # fill_with_panels_vertical!
            #------------------------------------------------------
            def fill_with_panels_horizontal!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is square cut
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness)
                    ridge_plumb_opposite = Math.sin(plumb_angle_in_radians)*ridge_plumb_hypot
                    top_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    top_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0.0
                    ridge_plumb_opposite = 0.0
                    top_plumb_offset = 0.0
                    top_two_by_offset = TWO_BY_THICKNESS
                end # if

                if eave_style == PLUMB_CUT
                    bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    bottom_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif eave_style == SQUARE_CUT
                    bottom_plumb_offset = 0.0
                    bottom_two_by_offset = TWO_BY_THICKNESS
                end # if

                width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot+ridge_overhang_hypot
                bs_height = height-bottom_plumb_offset-bottom_two_by_offset+top_plumb_offset
                bs_width = width - 2*TWO_BY_THICKNESS
                if ridge_overhang > 0
                    bs_height = bs_height-top_two_by_offset
                end # if
                bs_y_offset = -eave_overhang_hypot+bottom_plumb_offset+bottom_two_by_offset

                denom_horizontal = (LONG_SPACING)/12
                number_of_panels_horizontal = SIP_tools.panels_in(width/12,denom_horizontal)
                whole_panels_horizontal = number_of_panels_horizontal[0]
                fractional_panel_horizontal = number_of_panels_horizontal[1]
                if fractional_panel_horizontal < 0.25
                    fractional_panel_horizontal = 0.0
                end # if
            
                denom_veritcal = (STANDARD_SPACING)/12
                number_of_panels_veritcal = SIP_tools.panels_in(height/12,denom_veritcal)
                whole_panels_veritcal = number_of_panels_veritcal[0]
                fractional_panel_veritcal = number_of_panels_veritcal[1]
                if fractional_panel_veritcal < 0.25
                    fractional_panel_veritcal = 0.0
                end # if

                # add SIP panels
                # keep an array of added panels
                panels = []
                row_count = 0
                column_count = 0
                panel_count = 0
                while row_count <= whole_panels_veritcal
                    column_count = 0
                    puts("Row count: #{row_count} of #{whole_panels_veritcal} |.#{fractional_panel_veritcal} rows") if DEBUG
                    puts("Column count: #{column_count} of #{whole_panels_horizontal} |.#{fractional_panel_horizontal} columns") if DEBUG
                    if whole_panels_horizontal > 0
                        #add panel
                        if row_count == whole_panels_veritcal # add fractional height x 24'
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,fractional_panel_veritcal*12,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+STANDARD_SPACING*row_count,floor_thickness,270,0,0,entities_in_object)
                        else # add 8'x24' panels
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,EIGHT_FOOT_PANEL,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+STANDARD_SPACING*row_count,floor_thickness,270,0,0,entities_in_object)
                        end # if
                        panels[panel_count] = panel

                        # add vertical block spline
                        
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,floor_thickness-1,-left_rake_overhang+LONG_SPACING+BS_OFFSET,bs_y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                        # mitre end if needed
                        lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians) if ridge_style == PLUMB_CUT
                        lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians) if eave_style == PLUMB_CUT                               
                        panel_count += 1
                        column_count += 1
                    end # if
                    while column_count < whole_panels_horizontal
                        #add  panel
                        new_panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,TWENTY_FOUR_FOOT_PANEL)
                        panel = new_panel
                        panels[panel_count] = panel

                        # add vertical block spline
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,floor_thickness-1,-left_rake_overhang+((column_count+1)*LONG_SPACING)+BS_OFFSET,bs_y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                        lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians)if ridge_style == PLUMB_CUT
                        lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians)if eave_style == PLUMB_CUT

                        panel_count += 1
                        column_count += 1
                    end # while

                    if fractional_panel_horizontal >= 0.25
                        if whole_panels_horizontal > 0 # if more than 1 column wide
                            panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,fractional_panel_horizontal*12)

                        elsif whole_panels_horizontal == 0 # only one column wide
                            if whole_panels_veritcal == row_count # if panel is a fractional height
                                panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,fractional_panel_veritcal*12,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+(row_count*STANDARD_SPACING),floor_thickness,270,0,0,entities_in_object)
                            else
                                panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,EIGHT_FOOT_PANEL,floor_thickness,-left_rake_overhang,-eave_overhang_hypot+(row_count*STANDARD_SPACING),floor_thickness,270,0,0,entities_in_object)
                            end # if
                        end # if
                        panels[panel_count] = panel
                        panel_count += 1
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                    # add horizontal block spline and horizontal echases
                    if (row_count < whole_panels_veritcal) && (whole_panels_veritcal > 0)
                        # add block spline
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_width,BS_THICKNESS,floor_thickness-1,-left_rake_overhang+TWO_BY_THICKNESS,-eave_overhang_hypot+TWO_BY_THICKNESS+((row_count+1)*STANDARD_SPACING)-BS_THICKNESS-GAP/2,floor_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)

                        # add chases at 4' OC starting at 2'
                        center = Geom::Point3d.new(-left_rake_overhang,CHASE_V1_OFFSET+(row_count*STANDARD_SPACING)-eave_overhang_hypot,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Roof Chase")

                        center = Geom::Point3d.new(-left_rake_overhang,CHASE_V2_OFFSET+(row_count*STANDARD_SPACING)-eave_overhang_hypot,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Roof Chase")
                    else # add chases at center of panel
                        center = Geom::Point3d.new(-left_rake_overhang,panel.height/2+(row_count*STANDARD_SPACING)-eave_overhang_hypot,floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Roof Chase")
                    end # if
                    row_count += 1
                end # while 

                # bevel ends of panels
                total_panels = panels.count
                last_row_of_panels = panels[(total_panels-whole_panels_horizontal-1)..(total_panels-1)]
                puts("# of Panels to bevel at Top: #{last_row_of_panels.count}") if DEBUG && (ridge_style==PLUMB_CUT)
                first_row_of_panels = panels[0..whole_panels_horizontal]
                puts("# of Panels to bevel at Bottom: #{first_row_of_panels.count}") if DEBUG && (eave_style==PLUMB_CUT)
                if ridge_style == PLUMB_CUT
                    last_row_of_panels.each {|panel|
                        panel.bevel_panel!(TOP_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
                if eave_style == PLUMB_CUT
                    first_row_of_panels.each {|panel|
                        puts("Plumb angle sent: #{plumb_angle_in_radians.radians}")
                        panel.bevel_panel!(BOTTOM_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
            end # fill_with_panels_horizontal!
            #------------------------------------------------------
            def add_fascia_end_cap!
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,eave_overhang)
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,ridge_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                if eave_style == SQUARE_CUT
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Eave End Cap",pts,floor_thickness-2*SKIN_THICKNESS,-left_rake_overhang,-eave_overhang_hypot,floor_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)
                else
                    plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness-1)
                    plumb_opposite= SIP_tools.pitch_opposite(pitch,floor_thickness-1)
                    opposite_two_by = SIP_tools.pitch_opposite(pitch,TWO_BY_THICKNESS)
                    if eave_style == PLUMB_CUT
                        bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    else
                        bottom_plumb_offset = 0.0
                    end # if

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,-opposite_two_by,TWO_BY_THICKNESS]
                    pts[3] = [0,-opposite_two_by,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Beveled Eave End Cap",pts,plumb_hypot,-left_rake_overhang,-eave_overhang_hypot+plumb_opposite+bottom_plumb_offset,floor_thickness-SKIN_THICKNESS,270-plumb_angle_in_radians.radians,0,0,entities_in_object)
                end # if
                
            end # add_fascia_blocking
            #------------------------------------------------------
            def add_ridge_end_cap!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,ridge_overhang)
                if ridge_style == SQUARE_CUT
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Ridge End Cap",pts,floor_thickness-2*SKIN_THICKNESS,-left_rake_overhang,SIP_tools.distance_2pts(ridge.first,eave.first)+ridge_overhang_hypot-TWO_BY_THICKNESS,floor_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)
                elsif ridge_style == PLUMB_CUT
                    plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness-1)
                    two_by_opposite = SIP_tools.pitch_opposite(pitch,TWO_BY_THICKNESS)
                    plumb_angle_in_radians = Math.acos((floor_thickness-1)/plumb_hypot)
                    panel_plumb_opposite = SIP_tools.pitch_opposite(pitch,floor_thickness)
                    two_by_hypot = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    skin_plumb_opposite = SIP_tools.pitch_opposite(pitch,SKIN_THICKNESS)

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,-two_by_opposite,TWO_BY_THICKNESS]
                    pts[3] = [0,-two_by_opposite,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Beveled Ridge End Cap",pts,plumb_hypot,-left_rake_overhang,SIP_tools.distance_2pts(ridge.first,eave.first)+ridge_overhang_hypot+panel_plumb_opposite-skin_plumb_opposite-two_by_hypot,floor_thickness-SKIN_THICKNESS,270-plumb_angle_in_radians.radians,0,0,entities_in_object) # removed  
                end # if
            end # add_ridge_end_cap!
            #------------------------------------------------------
            def add_end_cap_right!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is plumb cut
                puts("Ridge style in right end cap: #{ridge_style}")
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness)
                    ridge_plumb_opposite = Math.sin(plumb_angle_in_radians)*ridge_plumb_hypot
                    top_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    top_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0.0
                    ridge_plumb_opposite = 0.0
                    top_plumb_offset = 0.0
                    top_two_by_offset = TWO_BY_THICKNESS
                end # if

                if eave_style == PLUMB_CUT
                    bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    bottom_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif eave_style == SQUARE_CUT
                    bottom_plumb_offset = 0.0
                    bottom_two_by_offset = TWO_BY_THICKNESS
                end # if

                width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot+ridge_overhang_hypot-bottom_plumb_offset-bottom_two_by_offset+top_plumb_offset
                if ridge_overhang > 0
                    height = height-top_two_by_offset
                end # if
                y_offset = -eave_overhang_hypot+bottom_plumb_offset+bottom_two_by_offset

                pts = []
                pts[0] = [0,0,0]
                pts[1] = [height,0,0]
                pts[2] = [height,0,TWO_BY_THICKNESS]
                pts[3] = [0,0,TWO_BY_THICKNESS]

                # add lumber
                lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Rake End Cap",pts,floor_thickness-1,SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang,y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

                # mitre end if needed
                lumber.mitre_2x!("top",plumb_angle_in_radians.radians) if ridge_style == PLUMB_CUT
                lumber.mitre_2x!("bottom",plumb_angle_in_radians.radians) if eave_style == PLUMB_CUT
            end # add_end_cap_right
            #------------------------------------------------------
            def add_end_cap_left!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is plumb cut
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,floor_thickness)
                    ridge_plumb_opposite = Math.sin(plumb_angle_in_radians)*ridge_plumb_hypot
                    top_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    top_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0.0
                    ridge_plumb_opposite = 0.0
                    top_plumb_offset = 0.0
                    top_two_by_offset = TWO_BY_THICKNESS
                end # if

                if eave_style == PLUMB_CUT
                    bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    bottom_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                elsif eave_style == SQUARE_CUT
                    bottom_plumb_offset = 0.0
                    bottom_two_by_offset = TWO_BY_THICKNESS
                end # if

                width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot+ridge_overhang_hypot-bottom_plumb_offset-bottom_two_by_offset+top_plumb_offset
                if ridge_overhang > 0
                    height = height-top_two_by_offset
                end # if
                y_offset = -eave_overhang_hypot+bottom_plumb_offset+bottom_two_by_offset
                pts = []
                pts[0] = [0,0,0]
                pts[1] = [height,0,0]
                pts[2] = [height,0,TWO_BY_THICKNESS]
                pts[3] = [0,0,TWO_BY_THICKNESS]

                lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Rake End Cap",pts,floor_thickness-1,-left_rake_overhang+TWO_BY_THICKNESS,y_offset,floor_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

                # mitre end if needed
                lumber.mitre_2x!("top",plumb_angle_in_radians.radians) if ridge_style == PLUMB_CUT
                lumber.mitre_2x!("bottom",plumb_angle_in_radians.radians) if eave_style == PLUMB_CUT
            end # add_end_cap_left
            #------------------------------------------------------
            # Returns an array of Point3Ds on the top of the object - CHANGED
            def top
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by Y values
                points.sort_by! {|point| point.z}

                # select Point3Ds with Y values equal to highest Y value
                max_y_pt = points.last
                return_value = points.select {|point| point.y == max_z_pt.y}

                # sort left to right
                return_value.sort_by! {|point| point.x}

                return return_value
            end # top
            #------------------------------------------------------
            # Returns an array of Point3Ds on the bottom of the object - CHANGED
            def bottom
                
                # get Point3Ds on the front face
                points = front_corners_ordered
                # sort by Y values
                points.sort_by! {|point| point.y}

                # select Point3Ds with Y values equal to lowest Y value
                min_y_pt = points.first
                return_value = points.select {|point| point.y == min_y_pt.y}

                # sort left to right
                return_value.sort_by! {|point| point.x}

                return return_value
            end # bottom
            #------------------------------------------------------
            # Returns an array of Point3Ds on the right of the object - CHANGED
            def right
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by X values
                points.sort_by! {|point| point.x}

                # select Point3Ds with X values equal to max X value
                max_x_pt = points.last
                return_value = points.select {|point| point.x == max_x_pt.x}

                # sort bottom to top
                return_value.sort_by! {|point| point.y}

                return return_value
            end # right
            #------------------------------------------------------
            # Returns an array of Point3Ds on the left of the object - CHANGED
            def left
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by X values
                points.sort_by! {|point| point.x}

                # select Point3Ds with X values equal to max X value
                min_x_pt = points.first
                return_value = points.select {|point| point.x == min_x_pt.x}

                # sort bottom to top
                return_value.sort_by! {|point| point.y}

                return return_value
            end # left
            #------------------------------------------------------
            # returns the maximum length between the top and the bottom points
            # of the left and right sides - CHANGED
            def height                 
                points = all_points
                lowest_pt = points.first
                min_y = MAX_VALUE
                points.each {|point|
                    if point.y < min_y
                        min_y = point.y
                        lowest_pt = point
                    end # if
                }
                max_y = -MAX_VALUE
                highest_pt = points.first
                points.each {|point|
                    if point.y > max_y
                        max_y = point.y
                        highest_pt = point
                    end # if
                }
                return_value = (highest_pt.y - lowest_pt.y).to_l
            
                return return_value
            end # height
            #------------------------------------------------------
            # Returns an array of Point3D ordered from lower left clockwise
            # <type> is a dictionary entry describing the face to target
            # returns an array of Point3ds for the <type> face - CHANGED
            def corners_ordered(type)
                # get face
                
                face = find_faces(type).first

                # get transformation of object
                trans = @object.transformation

                # get outer loop of face
                new_loop = face.outer_loop.vertices
                return_value = []
                count = 0
                # get an array of Point3Ds  not transformed!
                new_loop.each {|point|
                    return_value[count] = point.position#.transform! trans
                    count += 1
                } # each
            
                # find the Point3D with the minimum X and minimum y value, lower left corner point
                min_x = MAX_VALUE
                min_y = MAX_VALUE
                count = 0
                min_count = 0
                min_x = return_value.select {|point|
                    if ((point.x <= min_x) && (point.z <= min_y))
                        min_x = point.x
                        min_y = point.y
                        min_count = count
                    end # if
                    count += 1
                } # each

                # rotate so that Left Most is in position [0]
                return_value.rotate!(min_count)

                return return_value
            end # corners_ordered
        end # SIP_floor
    end # SIP_structures
end # TLH_Structures_LLC