module Sketchup
    module Extensions
        module SIP_structures
            # SIP_door_installer plays the role of door installer
            module SIP_door_installer
                def self.new_door_dialog
                    model = Sketchup.active_model
                    selections = model.selection
                    if (selections.count == 1) 
                        wall_object = selections.first
                        if(wall_object.is_a?(Sketchup::ComponentInstance))
                            # get a new SIP_wall class instance
                            type = wall_object.get_attribute(SIP_DICTIONARY,TYPE)
                            definition = wall_object.get_attribute(SIP_DICTIONARY,DEFINITION)
                            wall = SIP_wall.new(type:type,definition:definition,object:wall_object)

                            prompts = ["Door Height (inches):","Centerline from Edge (inches):","Which Edge","Rough Opening Width (inches):","Rough Opening Height:","Framing Type:"]
                            defaults = [96.0, 43.5,"Right",36.0,96.0, "Just Bucks"]
                            list = ["","","Right|Left","","","Just Bucks|Panel Header|Beam Header"]
                            if (input = UI.inputbox(prompts, defaults, list, "Insert Door in Wall"))
                                header_height = input[0]
                                center_line = input[1]
                                measure_from = input[2]
                                ro_width = input[3]
                                ro_height = input[4]
                                structure_type = input[5]

                                # if measuring from the right of wall
                                if measure_from == "Right"
                                    center_line = wall.width-center_line
                                end # if

                                # start an undo-able session
                                model.start_operation('Add Door', true)

                                # add door opening to wall face
                                door = SIP_builder.insert_object(SIP_door,structure_type,ro_height,ro_width,wall.thickness,center_line+ro_width/2,0,header_height-ro_height,270,wall.entities_in_object)
                                puts("Rough Opening #{door.ro}")
                                
                                # add structure               
                                case structure_type
                                    when "Just Bucks"
                                        puts("Just Bucks")
                                        self.add_just_bucks(wall,door)
                                    when "Panel Header"
                                        self.add_panel_header(wall,door)
                                    when "Beam Header"
                                        self.add_beam_header(wall,door)
                                    else
                                        #future framing options
                                end # case

                                # end an undo-able session
                                model.commit_operation
                            end # if
                        end # if
                    else
                        UI.messagebox("ERROR: PLEASE SELECT A WALL TO ADD A DOOR")
                    end # if
                end # new_door_dialog
                #-----------------------------------------------------
                def self.add_just_bucks(wall,door)
                    points = door.front_corners_ordered

                    header_start = [points[1].x,points[1].y,points[1].z]
                    header_end = [points[2].x,points[2].y,points[2].z]
                    sill_start = [points[0].x,points[0].y,points[0].z]
                    sill_end = [points[3].x,points[3].y,points[3].z]

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+3,1.5,wall.thickness-1,header_start.x-1.5,0.5,header_start.z,0,wall.entities_in_object)

                    # insert side bucks
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.z-1.5,1.5,wall.thickness-1,sill_start.x,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_end.z-1.5,1.5,wall.thickness-1,sill_end.x+1.5,0.5,1.5,270,wall.entities_in_object)
                end # add_just_bucks
                #------------------------------------------------------
                def self.add_panel_header(wall,door)
                    points = door.front_corners_ordered

                    header_start = [points[1].x,points[1].y,points[1].z]
                    header_end = [points[2].x,points[2].y,points[2].z]
                    sill_start = [points[0].x,points[0].y,points[0].z]
                    sill_end = [points[3].x,points[3].y,points[3].z]

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+3,1.5,wall.thickness-1,header_start.x-1.5,0.5,header_start.z,0,wall.entities_in_object)

                    # insert header panel above window
                    panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+2.75,wall.height-header_end.z,wall.thickness,header_start.x-1.375,0.0,header_start.z,0,wall.entities_in_object)
 
                    if sill_start.z > 0
                        # insert sill plate
                        lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),1.5,wall.thickness-1,sill_start.x,0.5,sill_start.z-1.5,0,wall.entities_in_object)

                        # insert sill panels below window
                        panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+2.75,sill_start.z,wall.thickness,sill_start.x-1.375,0.0,0,0,wall.entities_in_object)
                    end # if

                    # insert jack studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_start.z-1.5,1.5,wall.thickness-1,sill_start.x,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_end.z-1.5,1.5,wall.thickness-1,header_end.x+1.5,0.5,1.5,270,wall.entities_in_object)


                    # insert cripples studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_start.z-3,1.5,wall.thickness-1,header_start.x,0.5,header_start.z+1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_end.z-3,1.5,wall.thickness-1,header_end.x+1.5,0.5,header_start.z+1.5,270,wall.entities_in_object)

                    # insert king studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_start.x-1.5,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_end.x+3.0,0.5,1.5,270,wall.entities_in_object)
                end # add_panel_header
                #------------------------------------------------------
                def self.add_beam_header(wall,door)
                    points = door.front_corners_ordered

                    header_start = [points[1].x,points[1].y,points[1].z]
                    header_end = [points[2].x,points[2].y,points[2].z]
                    sill_start = [points[0].x,points[0].y,points[0].z]
                    sill_end = [points[3].x,points[3].y,points[3].z]

                    # insert header beam
                    beam_component = SIP_builder.insert_object(SIP_insulbeam,"Header",header_start.distance(header_end)+3,11.25,wall.thickness-1,header_start.x-1.5,0.5,wall.height-11.25,0,wall.entities_in_object)

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end),1.5,wall.thickness-1,header_start.x,0.5,header_start.z,0,wall.entities_in_object)

                    # insert header panel above window
                    panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+2.75,wall.height-header_end.z-9.75,wall.thickness,header_start.x-1.375,0.0,header_start.z,0,wall.entities_in_object)
 
                    if sill_start.z > 0
                        # insert sill plate
                        lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),1.5,wall.thickness-1,sill_start.x,0.5,sill_start.z-1.5,0,wall.entities_in_object)

                        # insert sill panels below window
                        panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+2.75,sill_start.z,wall.thickness,sill_start.x-1.375,0.0,0,0,wall.entities_in_object)
                    end # if

                    # insert jack studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-1.5,1.5,wall.thickness-1,sill_start.x,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-1.5,1.5,wall.thickness-1,header_end.x+1.5,0.5,1.5,270,wall.entities_in_object)

                    # insert king studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_start.x-1.5,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_end.x+3.0,0.5,1.5,270,wall.entities_in_object)
                end # add_panel_header
            end # SIP_window
        end # SIP_structures
    end # Extensions
end # Sketchup