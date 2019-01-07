#require 'sketchup.rb'
#require 'SIP/SIP_utilities.rb'
#require 'SIP/SIP_wall.rb'
#require 'SIP/SIP_panel.rb'
#require 'SIP/SIP_2x.rb'
#require 'SIP/SIP_BS.rb'
#require 'SIP/SIP_insulbeam.rb'

module Sketchup
    module Extensions
        module SIP_structures
            # window installer role
            module SIP_window
                def self.new_window_dialog
                    model = Sketchup.active_model
                    selections = model.selection
                    if (selections.count == 1) 
                        wall = selections.first
                        if(wall.is_a?(Sketchup::ComponentInstance))
                            prompts = ["Window Height (inches):","Centerline from Edge (inches):","Which Edge","Rough Opening Width (inches):","Rough Opening Height:","Framing Type:"]
                            defaults = [96.0, 43.5,"Right",36.0,60.0, "Just Bucks"]
                            list = ["","","Right|Left","","","Just Bucks|Panel Header|Beam Header"]
                            if (input = UI.inputbox(prompts, defaults, list, "Insert Window in Wall"))
                                entities_in_wall = wall.definition.entities
                                entity_count = 0
                                not_found = true

                                # if measuring from the left of wall
                                if input[2] == "Left"
                                    input[1] = SIP_wall.width(wall)-input[1]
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
                                window = SIP_utilities.add_face(entities_in_wall,pts,"foam",false)
                                window.layer = SIP_utilities.add_layer("1 - Windows & Doors")
                                
                                # add structure               
                                case input[5]
                                    when "Just Bucks"
                                        self.add_just_bucks(wall,entities_in_wall,window)
                                    when "Panel Header"
                                        self.add_panel_header(wall,entities_in_wall,window)
                                    when "Beam Header"
                                        self.add_beam_header(wall,entities_in_wall,window)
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
                def self.add_just_bucks(wall,entities_in_wall,window)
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
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",header_start.distance(header_end)+3,1.5,thickness-1,header_start.x-1.5,0.5,header_start.z,0,entities_in_object)

                    #lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", header_start.distance(header_end)+3, 1.5, SIP_wall.depth(wall)-1, header_start.x-1.5,header_start.y-(SIP_wall.depth(wall)-0.5),header_start.z)

                    # insert sill plate
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(sill_end)+3,1.5,thickness-1,sill_start.x-1.5,0.5,sill_start.z-1.5,0,entities_in_object)

                    #lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", sill_start.distance(sill_end)+3, 1.5, SIP_wall.depth(wall)-1, sill_start.x-1.5,sill_start.y-(SIP_wall.depth(wall)-0.5),sill_start.z-1.5)

                    # insert side bucks
                    pts = []
                    pts[0] = [sill_start.x,sill_start.y-0.5,sill_start.z]
                    pts[1] = [sill_start.x+header_start.z-sill_start.z,sill_start.y-0.5,sill_start.z]
                    pts[2] = [sill_start.x+header_start.z-sill_start.z,sill_start.y-0.5,sill_start.z+1.5]
                    pts[3] = [sill_start.x,sill_start.y-0.5,sill_start.z+1.5]
                    
                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_start.distance(header_start),1.5,thickness-1,sill_start.x-1.5,0.5,sill_start.z,270,entities_in_object)

                    #lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "Buck",pts, SIP_wall.depth(wall)-1)
                    #lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])

                    lumber_component = SIP_builder.insert_object(SIP_2x,"Buck",sill_end.distance(header_end),1.5,thickness-1,sill_end.x+1.5,0.5,sill_end.z,270,entities_in_object)
                    
                    
                    #lumber_component = lumber_component.copy
                    #lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    #move_by = [sill_end.x-sill_start.x+1.5,0,0]
                    #rotate_pt = [sill_end.x+1.5,sill_end.y-0.5,sill_end.z]
                    #move_transformation = Geom::Transformation.new(move_by)
                    #lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # pushpull window in wall
                    window.pushpull(thickness)
                end # add_just_bucks
                #------------------------------------------------------
                def self.add_panel_header(wall,entities_in_wall,window)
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
                    lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", header_start.distance(header_end)+3, 1.5, SIP_wall.depth(wall)-1, header_start.x-1.5,header_start.y-(SIP_wall.depth(wall)-0.5),header_start.z)

                    # insert header panels below Insulbeam
                    SIP_panel.add_sip_panel(entities_in_wall, "SIP","Panel",SIP_wall.height(wall)-header_start.z,header_start.distance(header_end)+2.75,-SIP_wall.depth(wall),header_start.x-1.375,header_start.y,header_start.z)

                    # insert sill plate
                    lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", sill_start.distance(sill_end), 1.5, SIP_wall.depth(wall)-1, sill_start.x,sill_start.y-(SIP_wall.depth(wall)-0.5),sill_start.z-1.5)

                    # insert sill panels below window
                    SIP_panel.add_sip_panel(entities_in_wall, "SIP","Panel",sill_start.z,sill_start.distance(sill_end)+2.75,-SIP_wall.depth(wall),header_start.x-1.375,sill_start.y,0)

                    # insert jack studs
                    pts = []
                    pts[0] = [sill_start.x,sill_start.y-0.5,1.5]
                    pts[1] = [sill_start.x+header_start.z-1.5,sill_start.y-0.5,1.5]
                    pts[2] = [sill_start.x+header_start.z-1.5,sill_start.y-0.5,3]
                    pts[3] = [sill_start.x,sill_start.y-0.5,3]
                    
                    lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "Jack",pts, SIP_wall.depth(wall)-1)
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])
                    lumber_component = lumber_component.copy
                    lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    move_by = [header_end.x-sill_start.x+1.5,0,0]
                    rotate_pt = [header_end.x+1.5,header_end.y-0.5,1.5]
                    move_transformation = Geom::Transformation.new(move_by)
                    lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # insert cripples studs
                    pts = []
                    pts[0] = [sill_start.x,sill_start.y-0.5,header_start.z+1.5]
                    pts[1] = [sill_start.x+SIP_wall.height(wall)-header_start.z-3,sill_start.y-0.5,header_start.z+1.5]
                    pts[2] = [sill_start.x+SIP_wall.height(wall)-header_start.z-3,sill_start.y-0.5,header_start.z+3]
                    pts[3] = [sill_start.x,sill_start.y-0.5,header_start.z+3]
                    
                    lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "Cripples",pts, SIP_wall.depth(wall)-1)
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])
                    lumber_component = lumber_component.copy
                    lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    move_by = [header_end.x-sill_start.x+1.5,0,0]
                    rotate_pt = [header_end.x+1.5,header_end.y-0.5,header_end.z+1.5]
                    move_transformation = Geom::Transformation.new(move_by)
                    lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # insert king studs
                    pts = []
                    pts[0] = [sill_start.x-1.5,sill_start.y-0.5,1.5]
                    pts[1] = [sill_start.x-1.5+SIP_wall.height(wall)-3,sill_start.y-0.5,1.5]
                    pts[2] = [sill_start.x-1.5+SIP_wall.height(wall)-3,sill_start.y-0.5,3]
                    pts[3] = [sill_start.x-1.5,sill_start.y-0.5,3]
                    
                    lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "King",pts, SIP_wall.depth(wall)-1)
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])
                    lumber_component = lumber_component.copy
                    lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    move_by = [header_end.x-sill_start.x+4.5,0,0]
                    rotate_pt = [header_end.x+3,header_end.y-0.5,1.5]
                    move_transformation = Geom::Transformation.new(move_by)
                    lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # pushpull window in wall
                    window.pushpull(-SIP_wall.depth(wall))
                end # add_panel_header
                #------------------------------------------------------
                def self.add_beam_header(wall,entities_in_wall,window)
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
                    lumber_component = SIP_insulbeam.add_insulbeam(entities_in_wall, "I-Beam", "Header", header_start.distance(header_end)+3,-11.25, SIP_wall.depth(wall)-1, header_start.x-1.5,header_start.y-(SIP_wall.depth(wall)-0.5),SIP_wall.height(wall))

                    # insert header panels below Insulbeam
                    SIP_panel.add_sip_panel(entities_in_wall, "SIP","Panel",SIP_wall.height(wall)-11.25+1.5-header_start.z,header_start.distance(header_end)+2.75,-SIP_wall.depth(wall),header_start.x-1.375,header_start.y,header_start.z)

                    # insert header plate
                    lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", header_start.distance(header_end), 1.5, SIP_wall.depth(wall)-1, header_start.x,header_start.y-(SIP_wall.depth(wall)-0.5),header_start.z)

                    # insert sill plate
                    lumber_component = SIP_2x.add_2x(entities_in_wall, "SC2x", "Buck", sill_start.distance(sill_end), 1.5, SIP_wall.depth(wall)-1, sill_start.x,sill_start.y-(SIP_wall.depth(wall)-0.5),sill_start.z-1.5)

                    # insert sill panels below window
                    SIP_panel.add_sip_panel(entities_in_wall, "SIP","Panel",sill_start.z,sill_start.distance(sill_end)+2.75,-SIP_wall.depth(wall),header_start.x-1.375,sill_start.y,0)

                    # insert jack studs
                    pts = []
                    pts[0] = [sill_start.x,sill_start.y-0.5,1.5]
                    pts[1] = [sill_start.x+SIP_wall.height(wall)-11.25-1.5,sill_start.y-0.5,1.5]
                    pts[2] = [sill_start.x+SIP_wall.height(wall)-11.25-1.5,sill_start.y-0.5,3]
                    pts[3] = [sill_start.x,sill_start.y-0.5,3]
                    
                    lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "Jack",pts, SIP_wall.depth(wall)-1)
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])
                    lumber_component = lumber_component.copy
                    lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    move_by = [header_end.x-sill_start.x+1.5,0,0]
                    rotate_pt = [header_end.x+1.5,header_end.y-0.5,1.5]
                    move_transformation = Geom::Transformation.new(move_by)
                    lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # insert king studs
                    pts = []
                    pts[0] = [sill_start.x-1.5,sill_start.y-0.5,1.5]
                    pts[1] = [sill_start.x-1.5+SIP_wall.height(wall)-3,sill_start.y-0.5,1.5]
                    pts[2] = [sill_start.x-1.5+SIP_wall.height(wall)-3,sill_start.y-0.5,3]
                    pts[3] = [sill_start.x-1.5,sill_start.y-0.5,3]
                    
                    lumber_component = SIP_2x.add_2x_by_points(entities_in_wall, "SC2x", "King",pts, SIP_wall.depth(wall)-1)
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,pts[0])
                    lumber_component = lumber_component.copy
                    lumber_component.layer = SIP_utilities.add_layer("5 - PanFraming")
                
                    move_by = [header_end.x-sill_start.x+4.5,0,0]
                    rotate_pt = [header_end.x+3,header_end.y-0.5,1.5]
                    move_transformation = Geom::Transformation.new(move_by)
                    lumber_component.move! move_transformation
                    lumber_component = SIP_2x.rotate(lumber_component,0,1,0,-90.degrees,rotate_pt)

                    # pushpull window in wall
                    window.pushpull(-SIP_wall.depth(wall))
                end # add_panel_header
                #------------------------------------------------------
                # Reload extension by running this method from the Ruby Console:
                # Example::SIP_window.reload
                def self.reload
                    original_verbose = $VERBOSE
                    $VERBOSE = nil
                    pattern = File.join(__dir__, '**/*.rb')
                    UI.messagebox("Pattern:#{pattern}")
                    Dir.glob(pattern).each { |file|
                        #UI.messagebox("File: #{file}")
                        load file
                    }.size
                    ensure
                        $VERBOSE = original_verbose
                end # reload

            end # SIP_window
        end # SIP_structures
    end # Extensions
end # Sketchup