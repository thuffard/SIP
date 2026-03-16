module TLH_Structures_LLC
    module SIP_structures
        # SIP_window_installer plays the role of window installer
        module SIP_window_installer
            def self.new_window_dialog
                model = Sketchup.active_model
                selections = model.selection
                if (selections.count == 1) 
                    wall_object = selections.first

                    if(wall_object.is_a?(Sketchup::ComponentInstance))
                        # get a new SIP_wall class instance
                        type = wall_object.get_attribute(SIP_DICTIONARY,TYPE)
                        definition = wall_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                        wall = SIP_wall.new(type:type,definition:definition,object:wall_object)

                        default_header_height = model.get_attribute(SIP_DICTIONARY,STANDARD_HEADER_HEIGHT,80)
                        default_center_line = wall.width/2



                        prompts = ["Window Height (inches):","Centerline from Edge (inches):","Which Edge","Rough Opening Width (inches):","Rough Opening Height:","Framing Type:"]
                        defaults = [default_header_height.inch, default_center_line.inch,"Right",(36.0).inch,(60.0).inch, WINDOW_JUST_BUCKS]
                        list = ["","","Right|Left","","",WINDOW_OPTIONS]
                        if (input = UI.inputbox(prompts, defaults, list, "Insert Window in Wall"))

                            header_height = input[0]
                            center_line = input[1]
                            measure_from = input[2]
                            ro_width = input[3]
                            ro_height = input[4]
                            structure_type = input[5]
                            status = IDOK
                            if (wall.height-12) < header_height
                                status = UI.messagebox("ERROR MESSAGE #{self}: The header height is within 12 inches of the top of the wall.  You may experience unexpected results.  Click on Cancel to start over, OK to continue",MB_OKCANCEL)
                            elsif header_height < ro_height
                                status = UI.messagebox("ERROR MESSAGE #{self}: The header height is lower than the rough opening height.  You may experience unexpected results.  Click on Cancel to start over, OK to continue",MB_OKCANCEL)
                            end # if

                            if status == IDOK
                                # if measuring from the right of wall
                                if measure_from == "Right"
                                    center_line = wall.width-center_line
                                end # if

                                # start an undo-able session
                                model.start_operation('Add Window', true)

                                # add window into wall
                                puts("Locate at: #{(center_line-ro_width/2).inch},#{0.inch},#{(header_height-ro_height).inch}")
                                window = SIP_builder.insert_object(SIP_window,structure_type,ro_width,ro_height,wall.thickness,center_line-ro_width/2,0,header_height-ro_height,0,0,0,wall.entities_in_object)
                                puts("Rough Opening #{window.ro}")
                                # add structure               
                                case input[5]
                                    when WINDOW_JUST_BUCKS
                                        self.add_just_bucks(wall,window)
                                    when WINDOW_PANEL_HEADER
                                        self.add_panel_header(wall,window)
                                    when WINDOW_PANEL_HEADER_NO_KINGS
                                        self.add_panel_header_no_kings(wall,window)
                                    when WINDOW_BEAM_HEADER
                                        self.add_beam_header(wall,window)
                                    when WINDOW_ONLY
                                        # just add the window component
                                    else
                                        puts("Looking for another option.")
                                        # future framing options
                                end # case
                                # end an undo-able session
                                model.commit_operation
                            end #if
                        else
                            puts("User canceled window addition.")
                        end # if
                    end # if
                else
                    UI.messagebox("ERROR: PLEASE SELECT A WALL TO ADD A WINDOW")
                end # if
            end # new_window_dialog
            #-----------------------------------------------------
            def self.add_just_bucks(wall,window)
                points = window.front_corners_ordered

                puts("Raw points:")
                points.each {|point|puts point.to_s}
                trans = window.object.transformation
                points.each {|point| point.transform! trans}
                puts("Tranformed points:")
                points.each {|point|puts point.to_s}

                header_start = [points[1].x,points[1].y,points[1].z]
                header_end = [points[2].x,points[2].y,points[2].z]
                sill_start = [points[0].x,points[0].y,points[0].z]
                sill_end = [points[3].x,points[3].y,points[3].z]
                puts("Header: #{header_start}-#{header_end}")
                puts("Sill: #{sill_start}-#{sill_end}")

                # insert header plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z,0,0,0,wall.entities_in_object)

                # insert sill plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end)+2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,sill_start.z-TWO_BY_THICKNESS,0,0,0,wall.entities_in_object)

                # insert side bucks
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(header_start),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,sill_start.z,0,270,0,wall.entities_in_object)

                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_end.distance(header_end),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,sill_end.z,0,270,0,wall.entities_in_object)
                end # add_just_bucks
            #------------------------------------------------------
            def self.add_panel_header(wall,window)
                points = window.front_corners_ordered

                puts("Raw points:")
                points.each {|point|puts point.to_s}
                trans = window.object.transformation
                points.each {|point| point.transform! trans}
                puts("Tranformed points:")
                points.each {|point|puts point.to_s}
                

                header_start = [points[1].x,points[1].y,points[1].z]
                header_end = [points[2].x,points[2].y,points[2].z]
                sill_start = [points[0].x,points[0].y,points[0].z]
                sill_end = [points[3].x,points[3].y,points[3].z]

                # insert header plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z,0,0,0,wall.entities_in_object)

                # insert header panel above window
                puts("INSERTING HEADER PANEL: #{wall.height}-#{header_end.z}")
                panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+(2*TWO_BY_THICKNESS-2*GAP),wall.height-header_end.z,wall.thickness,header_start.x-(TWO_BY_THICKNESS-GAP),0.0,header_start.z,0,0,0,wall.entities_in_object)

                # insert sill plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,sill_start.z-TWO_BY_THICKNESS,0,0,0,wall.entities_in_object)

                # insert sill panels below window
                panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+(2*TWO_BY_THICKNESS-2*GAP),sill_start.z,wall.thickness,sill_start.x-(TWO_BY_THICKNESS-GAP),0.0,0,0,0,0,wall.entities_in_object)

                # insert jack studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_start.z-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_end.z-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)


                # insert cripples studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_start.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_end.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                # insert king studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_end.x+2*TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

            end # add_panel_header
            #------------------------------------------------------
            def self.add_panel_header_no_kings(wall,window)
                points = window.front_corners_ordered

                puts("Adding Window with Panel Header No Kings")
                puts("Raw points:") if DEBUG
                points.each {|point|puts point.to_s} if DEBUG
                trans = window.object.transformation
                points.each {|point| point.transform! trans}
                puts("Tranformed points:") if DEBUG
                points.each {|point|puts point.to_s} if DEBUG
                

                header_start = [points[1].x,points[1].y,points[1].z]
                header_end = [points[2].x,points[2].y,points[2].z]
                sill_start = [points[0].x,points[0].y,points[0].z]
                sill_end = [points[3].x,points[3].y,points[3].z]
                puts("Sill Start: (#{sill_start[0]},#{sill_start[1]},#{sill_start[2]})")
                puts("Sill End: (#{sill_end[0]},#{sill_end[1]},#{sill_end[2]})")

                # insert header plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z,0,0,0,wall.entities_in_object)

                # insert header panel above window
                panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+(0*TWO_BY_THICKNESS-2*GAP),wall.height-header_end.z,wall.thickness,header_start.x-(0*TWO_BY_THICKNESS-GAP),0.0,header_start.z,0,0,0,wall.entities_in_object)

                # insert sill plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,sill_start.z-TWO_BY_THICKNESS,0,0,0,wall.entities_in_object)

                # insert sill panels below window
                panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+(0*TWO_BY_THICKNESS-2*GAP),sill_start.z,wall.thickness,sill_start.x-(0*TWO_BY_THICKNESS-GAP),0.0,0,0,0,0,wall.entities_in_object)

                # insert jack studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_start.z-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_end.z-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                # insert cripples below window
                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",sill_start.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x+TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",sill_end.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                # insert double cripples above window
                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple1",wall.height-header_start.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple2",wall.height-header_start.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x+TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple3",wall.height-header_end.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple4",wall.height-header_end.z-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x,SKIN_THICKNESS,header_start.z+TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
            end # add_panel_header_no_kings
            #------------------------------------------------------
            def self.add_beam_header(wall,window)
                points = window.front_corners_ordered

                puts("Raw points:")
                points.each {|point|puts point.to_s}
                trans = window.object.transformation
                points.each {|point| point.transform! trans}
                puts("Tranformed points:")
                points.each {|point|puts point.to_s}

                header_start = [points[1].x,points[1].y,points[1].z]
                header_end = [points[2].x,points[2].y,points[2].z]
                sill_start = [points[0].x,points[0].y,points[0].z]
                sill_end = [points[3].x,points[3].y,points[3].z]

                # insert header beam
                beam_component = SIP_builder.insert_object(SIP_insulbeam,"Header",header_start.distance(header_end)+2*TWO_BY_THICKNESS,11.25,wall.thickness-2*SKIN_THICKNESS,header_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,wall.height-11.25,0,0,0,wall.entities_in_object)

                # insert header plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_start.x,SKIN_THICKNESS,header_start.z,0,0,0,wall.entities_in_object)

                # insert header panel above window
                panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+(2*TWO_BY_THICKNESS-2*GAP),wall.height-header_end.z-9.75,wall.thickness,header_start.x-(TWO_BY_THICKNESS-GAP),0.0,header_start.z,0,0,0,wall.entities_in_object)

                # insert sill plate
                lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,sill_start.z-TWO_BY_THICKNESS,0,0,0,wall.entities_in_object)

                # insert sill panels below window
                panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+(2*TWO_BY_THICKNESS-2*GAP),sill_start.z,wall.thickness,sill_start.x-(TWO_BY_THICKNESS-GAP),0.0,0,0,0,0,wall.entities_in_object)

                # insert jack studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,header_end.x+TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)

                # insert king studs
                lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_start.x-TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
                lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-2*TWO_BY_THICKNESS,TWO_BY_THICKNESS,wall.thickness-2*SKIN_THICKNESS,sill_end.x+2*TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,0,270,0,wall.entities_in_object)
            end # add_panel_header
        end # SIP_window
    end # SIP_structures
end # TLH_Structures_LLC