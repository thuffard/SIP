module Sketchup
    module Extensions
        module SIP_structures
            # window installer role
            module SIP_window_installer
                def self.new_window_dialog
                    model = Sketchup.active_model
                    selections = model.selection
                    if (selections.count == 1) 
                        wall_object = selections.first

                        if(wall_object.is_a?(Sketchup::ComponentInstance))
                            # get a new SIP_wall class instance
                            type = wall_object.get_attribute("attributes","type")
                            definition = wall_object.get_attribute("attributes","definition")
                            wall = SIP_wall.new(type:type,definition:definition,object:wall_object)

                            prompts = ["Window Height (inches):","Centerline from Edge (inches):","Which Edge","Rough Opening Width (inches):","Rough Opening Height:","Framing Type:"]
                            defaults = [96.0, 43.5,"Right",36.0,60.0, "Just Bucks"]
                            list = ["","","Right|Left","","","Just Bucks|Panel Header|Beam Header"]
                            if (input = UI.inputbox(prompts, defaults, list, "Insert Window in Wall"))
                                # if measuring from the right of wall
                                if input[2] == "Right"
                                    input[1] = wall.width-input[1]
                                end # if

                                # Create points for the rough opening
                                pts = []
                                pts[0] = [input[1]-input[3]/2,0,input[0]]
                                pts[1] = [input[1]-input[3]/2,0,input[0]-input[4]]
                                pts[2] = [input[1]+input[3]/2,0,input[0]-input[4]]
                                pts[3] = [input[1]+input[3]/2,0,input[0]]

                                # start an undo-able session
                                model.start_operation('Add Window', true)

                                # add window to wall face
                                window = wall.entities_in_object.add_face pts
                                SIP_tools.add_materials(window,"foam",false)
                                window.layer = SIP_tools.add_layer("1 - Windows & Doors")
                                window_faces = wall.entities_in_object.select {|entity|entity.layer == "1 - Windows & Doors"}
                                window_faces.each {|entity| entity.set_attribute("attributes","window sides")}
                                # add structure               
                                case input[5]
                                    when "Just Bucks"
                                        puts("Just Bucks")
                                        self.add_just_bucks(wall,window)
                                    when "Panel Header"
                                        self.add_panel_header(wall,window)
                                    when "Beam Header"
                                        self.add_beam_header(wall,window)
                                    else
                                        #future framing options
                                end # case
                                # end an undo-able session
                                model.commit_operation
                            end # if
                        end # if
                    else
                        UI.messagebox("ERROR: PLEASE SELECT A WALL TO ADD A WINDOW")
                    end # if
                end # new_window_dialog
                #-----------------------------------------------------
                def self.add_just_bucks(wall,window)
                    outline = window.edges
                    edge_count = 0
                    point_count = 0
                    x_pts = []
                    y_pts = []
                    z_pts = []

                    # find, sort edges of window to make header and sill points
                    while edge_count < outline.count
                        x_pts[point_count] = outline[edge_count].start.position.x
                        y_pts[point_count] = outline[edge_count].start.position.y
                        z_pts[point_count] = outline[edge_count].start.position.z
                        point_count +=1
                        x_pts[point_count] = outline[edge_count].end.position.x
                        y_pts[point_count] = outline[edge_count].end.position.y
                        z_pts[point_count] = outline[edge_count].end.position.z
                        point_count +=1
                        edge_count +=1
                    end # while
                    x_pts.sort!
                    y_pts.sort!
                    z_pts.sort!

                    header_start = [x_pts.first,y_pts.first,z_pts.last]
                    header_end = [x_pts.last,y_pts.first,z_pts.last]
                    sill_start = [x_pts.first,y_pts.first,z_pts.first]
                    sill_end = [x_pts.last,y_pts.first,z_pts.first]

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+3,1.5,wall.thickness-1,header_start.x-1.5,0.5,header_start.z,0,wall.entities_in_object)

                    # insert sill plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end)+3,1.5,wall.thickness-1,sill_start.x-1.5,0.5,sill_start.z-1.5,0,wall.entities_in_object)

                    # insert side bucks
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(header_start),1.5,wall.thickness-1,sill_start.x,0.5,sill_start.z,270,wall.entities_in_object)

                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_end.distance(header_end),1.5,wall.thickness-1,sill_end.x+1.5,0.5,sill_end.z,270,wall.entities_in_object)
                    
                    # pushpull window in wall
                    window.set_attribute("attributes","type","window side")
                    window.pushpull(wall.thickness)
                end # add_just_bucks
                #------------------------------------------------------
                def self.add_panel_header(wall,window)
                    outline = window.edges
                    edge_count = 0
                    point_count = 0
                    x_pts = []
                    y_pts = []
                    z_pts = []
                    while edge_count < outline.count
                        x_pts[point_count] = outline[edge_count].start.position.x
                        y_pts[point_count] = outline[edge_count].start.position.y
                        z_pts[point_count] = outline[edge_count].start.position.z
                        point_count +=1
                        x_pts[point_count] = outline[edge_count].end.position.x
                        y_pts[point_count] = outline[edge_count].end.position.y
                        z_pts[point_count] = outline[edge_count].end.position.z
                        point_count +=1
                        edge_count +=1
                    end # while
                    x_pts.sort!
                    y_pts.sort!
                    z_pts.sort!

                    header_start = [x_pts.first,y_pts.first,z_pts.last]
                    header_end = [x_pts.last,y_pts.first,z_pts.last]
                    sill_start = [x_pts.first,y_pts.first,z_pts.first]
                    sill_end = [x_pts.last,y_pts.first,z_pts.first]

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+3,1.5,wall.thickness-1,header_start.x-1.5,0.5,header_start.z,0,wall.entities_in_object)

                    # insert header panel above window
                    panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+2.75,wall.height-header_end.z,wall.thickness,header_start.x-1.375,0.0,header_start.z,0,wall.entities_in_object)
 
                    # insert sill plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),1.5,wall.thickness-1,sill_start.x,0.5,sill_start.z-1.5,0,wall.entities_in_object)

                    # insert sill panels below window
                    panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+2.75,sill_start.z,wall.thickness,sill_start.x-1.375,0.0,0,0,wall.entities_in_object)

                    # insert jack studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_start.z-1.5,1.5,wall.thickness-1,sill_start.x,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",header_end.z-1.5,1.5,wall.thickness-1,header_end.x+1.5,0.5,1.5,270,wall.entities_in_object)


                    # insert cripples studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_start.z-3,1.5,wall.thickness-1,header_start.x,0.5,header_start.z+1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Cripple",wall.height-header_end.z-3,1.5,wall.thickness-1,header_end.x+1.5,0.5,header_start.z+1.5,270,wall.entities_in_object)

                    # insert king studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_start.x-1.5,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_end.x+3.0,0.5,1.5,270,wall.entities_in_object)

                    # pushpull window in wall
                    window.set_attribute("attributes","type","window side")
                    window.pushpull(wall.thickness)
                end # add_panel_header
                #------------------------------------------------------
                def self.add_beam_header(wall,window)
                    outline = window.edges
                    edge_count = 0
                    point_count = 0
                    x_pts = []
                    y_pts = []
                    z_pts = []
                    while edge_count < outline.count
                        x_pts[point_count] = outline[edge_count].start.position.x
                        y_pts[point_count] = outline[edge_count].start.position.y
                        z_pts[point_count] = outline[edge_count].start.position.z
                        point_count +=1
                        x_pts[point_count] = outline[edge_count].end.position.x
                        y_pts[point_count] = outline[edge_count].end.position.y
                        z_pts[point_count] = outline[edge_count].end.position.z
                        point_count +=1
                        edge_count +=1
                    end # while
                    x_pts.sort!
                    y_pts.sort!
                    z_pts.sort!

                    header_start = [x_pts.first,y_pts.first,z_pts.last]
                    header_end = [x_pts.last,y_pts.first,z_pts.last]
                    sill_start = [x_pts.first,y_pts.first,z_pts.first]
                    sill_end = [x_pts.last,y_pts.first,z_pts.first]

                    # insert header beam
                    beam_component = SIP_builder.insert_object(SIP_insulbeam,"Header",header_start.distance(header_end)+3,11.25,wall.thickness-1,header_start.x-1.5,0.5,wall.height-11.25,0,wall.entities_in_object)

                    # insert header plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end),1.5,wall.thickness-1,header_start.x,0.5,header_start.z,0,wall.entities_in_object)

                    # insert header panel above window
                    panel = SIP_builder.insert_object(SIP_panel,"Header Panel",header_start.distance(header_end)+2.75,wall.height-header_end.z-9.75,wall.thickness,header_start.x-1.375,0.0,header_start.z,0,wall.entities_in_object)
 
                    # insert sill plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end),1.5,wall.thickness-1,sill_start.x,0.5,sill_start.z-1.5,0,wall.entities_in_object)

                    # insert sill panels below window
                    panel = SIP_builder.insert_object(SIP_panel,"Sill Panel",sill_start.distance(sill_end)+2.75,sill_start.z,wall.thickness,sill_start.x-1.375,0.0,0,0,wall.entities_in_object)

                    # insert jack studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-1.5,1.5,wall.thickness-1,sill_start.x,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Jack",wall.height-11.25-1.5,1.5,wall.thickness-1,header_end.x+1.5,0.5,1.5,270,wall.entities_in_object)

                    # insert king studs
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_start.x-1.5,0.5,1.5,270,wall.entities_in_object)
                    lumber_component = SIP_builder.insert_object(SIP_2x,"King",wall.height-3,1.5,wall.thickness-1,sill_end.x+3.0,0.5,1.5,270,wall.entities_in_object)

                    # pushpull window in wall
                    window.set_attribute("attributes","type","window side")
                    window.pushpull(wall.thickness)
                end # add_panel_header
            end # SIP_window
        end # SIP_structures
    end # Extensions
end # Sketchup