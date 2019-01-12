module Sketchup
    module Extensions
        module SIP_structures
            HIP = 1
            VALLEY = -1
            FLUSH = 0
            # SIP_roof class used to draw roofs
            class SIP_roof < SIP_object
                attr_reader :exterior_layer, :interior_layer, :pitch, :eave_overhang, :right_rake_overhang,:left_rake_overhang, :eave_style
                def post_initialize(**opts)
                    @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                    @interior_layer = opts[:interior_layer] || default_interior_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                    @pitch = opts[:pitch] || default_pitch
                    @eave_overhang = opts[:eave_overhang] || default_eave_overhang
                    @right_rake_overhang = opts[:right_rake_overhang] || default_right_rake_overhang
                    @left_rake_overhang = opts[:left_rake_overhang] || default_left_rake_overhang
                    @eave_style = opts[:eave_style] || default_eave_style
                end # post_initialize
                #------------------------------------------------------
                def default_pitch
                    raise NotImplementedError
                end # default_pitch
                #------------------------------------------------------
                def default_right_eave_overhang
                    0.0
                end # default_right_eave_overhang
                #------------------------------------------------------
                def default_left_eave_overhang
                    0.0
                end # default_left_eave_overhang
                #------------------------------------------------------
                def default_rake_overhang
                    0.0
                end # default_rake_overhang
                #------------------------------------------------------
                def default_eave_style
                    raise NotImplementedError
                end # default_eave_style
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
                def thickness
                    6.5
                end # thickness
                #------------------------------------------------------
                def add_faces(eave,ridge)

                    puts("Eave first0: #{eave.first}")

                    #radians = SIP_tools.radians_from_pitch(pitch)
                    #shift = Math.tan(radians)*eave_overhang#thickness
                    eave_overhang_hypot = SIP_tools.eave_overhang_hypot(pitch,eave_overhang)

                    eave_length = SIP_tools.distance_2pts(eave.first,eave.last)
                    ridge_length = SIP_tools.distance_2pts(ridge.first,ridge.last)
                    
                    eave_center = SIP_tools.center_2pts(eave.first,eave.last)
                    ridge_center =  SIP_tools.center_2pts(ridge.first,ridge.last)

                    eave_projected_center = SIP_tools.array_to_point(ridge_center).project_to_line(SIP_tools.line(eave.first,eave.last))
                    ridge_projects_center = SIP_tools.array_to_point(eave_center).project_to_line(SIP_tools.line(ridge.first,ridge.last))

                    if  SIP_tools.distance_2pts(eave.first,eave_projected_center)> ridge_length/2
                        left_type = HIP
                        puts("Hip on left")
                    elsif SIP_tools.distance_2pts(eave.first,eave_projected_center) < ridge_length/2
                        left_type = VALLEY
                        puts("Valley on left")
                    elsif
                        SIP_tools.distance_2pts(eave.first,eave_projected_center) == ridge_length/2
                        left_type = FLUSH
                        puts("Flush Rake on Left")
                    end #if

                    if  SIP_tools.distance_2pts(eave.last,eave_projected_center) > ridge_length/2
                        right_type = HIP
                        puts("Hip on right")
                    elsif SIP_tools.distance_2pts(eave.last,eave_projected_center) < ridge_length/2
                        right_type = VALLEY
                        puts("Valley on right")
                    elsif
                        SIP_tools.distance_2pts(eave.last,eave_projected_center) == ridge_length/2
                        right_type = FLUSH
                        puts("Flush Rake on Right")
                    end #if




                    start = SIP_tools.array_to_point(ridge.first)
                    finish = SIP_tools.array_to_point(ridge.last)
                    eave_ridge_left = (start.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a
                    eave_ridge_right = (finish.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a

                    #hypot_length = SIP_tools.distance_2pts(eave.first,ridge.first)
                    #adjacent_length = SIP_tools.distance_2pts(eave.first,eave_ridge_left)
                    #overhang_angle_in_radians = Math.acos(adjacent_length/hypot_length)
                    #overhang_angle_in_degrees = 90-overhang_angle_in_radians.radians
                    #left_eave_rake_extension = Math.tan(overhang_angle_in_degrees.degrees)*eave_overhang_hypot
                    left_eave_rake_extension = SIP_tools.eave_rake_extention(eave.first,ridge.first,pitch,eave_overhang)
                    puts("Left_eave_rake_extention: #{left_eave_rake_extension}")
                    puts("Eave first: #{eave.first}")
                    puts("Ridge first: #{ridge.first}")
                    puts("Pitch: #{pitch}")
                    puts("Eave overhang: #{eave_overhang}")
                    
                    if left_type == VALLEY
                        left_eave_rake_extension = -left_eave_rake_extension
                    end # if

                    #hypot_length = SIP_tools.distance_2pts(eave.last,ridge.last)
                    #adjacent_length = SIP_tools.distance_2pts(eave.last,eave_ridge_right)
                    #overhang_angle_in_radians = Math.acos(adjacent_length/hypot_length)
                    #overhang_angle_in_degrees = 90-overhang_angle_in_radians.radians
                    #right_eave_rake_extension = Math.tan(overhang_angle_in_degrees.degrees)*eave_overhang_hypot
                    right_eave_rake_extension = SIP_tools.eave_rake_extention(eave.last,ridge.last,pitch,eave_overhang)
                    if right_type == VALLEY
                        right_eave_rake_extension = -right_eave_rake_extension
                    end # if

                    # add Ceiling
                    ceiling_pts = []
                    ceiling_pts[0] = [-left_rake_overhang-left_eave_rake_extension,-eave_overhang_hypot,0]
                    ceiling_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension,-eave_overhang_hypot,0]
                    ceiling_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left)+SIP_tools.distance_2pts(ridge.first,ridge.last),SIP_tools.distance_2pts(eave_ridge_right,ridge.last),0]
                    ceiling_pts[3] = [-left_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left),SIP_tools.distance_2pts(eave_ridge_left,ridge.first),0]

                    puts("Bottom skin:")
                    SIP_tools.display_points_array(ceiling_pts)
                    
                    face = entities_in_object.add_face ceiling_pts
                    face.set_attribute "attributes", "type", "right side"
                    face.layer = SIP_tools.add_layer("1 - Ceiling")
                    SIP_tools.add_materials(face,"in_roof",true)
                    
                    # add Roof
                    roof_pts = []
                    roof_pts[0] = [-left_rake_overhang-left_eave_rake_extension,-eave_overhang_hypot,thickness]
                    roof_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension,-eave_overhang_hypot,thickness]
                    roof_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left)+SIP_tools.distance_2pts(ridge.first,ridge.last),SIP_tools.distance_2pts(eave_ridge_right,ridge.last),thickness]
                    roof_pts[3] = [-left_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left),SIP_tools.distance_2pts(eave_ridge_left,ridge.first),thickness]

                    puts("Top skin:")
                    SIP_tools.display_points_array(roof_pts)

                    face = entities_in_object.add_face roof_pts
                    face.set_attribute "attributes", "type", "right side"
                    face.layer = SIP_tools.add_layer("1 - Roof")
                    SIP_tools.add_materials(face,"ex_roof",true)

=begin
                    # add fascia
                    pts[0] = [-rake_overhang,-eave_overhang_hypot,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,-eave_overhang_hypot,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,-eave_overhang_hypot,thickness]
                    pts[3] = [-rake_overhang,-eave_overhang_hypot,thickness]
                    face = SIP_tools.add_face(group_entities,pts,"side_roof",false)
                    face.layer = SIP_tools.add_layer("1 - Fascia")

                    
                    # add left rake
                    pts[0] = [-rake_overhang,-eave_overhang_hypot,0]
                    pts[1] = [-rake_overhang,SIP_tools.distance_2pts(eave.last,ridge.last),0]
                    pts[2] = [-rake_overhang,SIP_tools.distance_2pts(eave.last,ridge.last)+shift,thickness]
                    pts[3] = [-rake_overhang,-eave_overhang_hypot,thickness]
                    face = SIP_tools.add_face(group_entities,pts,"side_roof",false)
                    face.layer = SIP_tools.add_layer("1 - Rake")

                    # add right rake
                    pts[0] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,-eave_overhang,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,SIP_tools.distance_2pts(eave.last,ridge.last),0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,SIP_tools.distance_2pts(eave.last,ridge.last)+shift,thickness]
                    pts[3] = [SIP_tools.distance_2pts(eave.first,eave.last)+rake_overhang,-eave_overhang,thickness]
                    face = SIP_tools.add_face(group_entities,pts,"side_roof",false)
                    face.layer = SIP_tools.add_layer("1 - Rake")
=end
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
                def fill_with_panels!
                    #add SIP panels
                    if height <= 96.0
                        vSIP_width = 288.0
                        vSIP_spacing = 288.125
                    elsif
                        vSIP_width = 96.0
                        vSIP_spacing = 96.125
                    end # if
                    denom = (vSIP_spacing)/12
                    number_of_panels = SIP_tools.panels_in(width/12,denom)
                    whole_panels = number_of_panels[0]
                    fractional_panel = number_of_panels[1]
                    if fractional_panel < 0.25
                        fractional_panel = 0
                    end # if
                   
                    if whole_panels > 0 then
                        #add panel
                        panel = SIP_builder.insert_object(SIP_panel,"SIP",vSIP_width,height,thickness,0,0,0,0,entities_in_object)

                        #add block splines
                        lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-3,3,thickness-1,vSIP_spacing+1.4375,0.5,1.5,270,entities_in_object)

                    end # if
                    panel_number = 1
                    while panel_number < whole_panels
                        #add  panel
                        new_panel = SIP_builder.add_panel_next_to_current(panel,"Right",vSIP_width)
                        panel = new_panel
                        #add block splines
                        lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-3,3,thickness-1,((panel_number+1)*vSIP_spacing)+1.4375,0.5,1.5,270,entities_in_object)

                        panel_number +=1
                    end # while
                    if fractional_panel >= 0.25
                        if whole_panels > 0
                            panel = SIP_builder.add_panel_next_to_current(panel,"Right",fractional_panel*12)
                        elsif whole_panels == 0
                            panel = SIP_builder.insert_object(SIP_panel,"SIP",fractional_panel*12,height,thickness,0,0,0,0,entities_in_object)
                        end # if
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                end # fill_with_panels
                #------------------------------------------------------
                def add_bottom_plate!
                    lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,1.5,thickness-1,0,0.5,0,0,entities_in_object)
                end # add_bottom_plate
                #------------------------------------------------------
                def add_top_plate!
                    lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,1.5,thickness-1,0,0.5,height-1.5,0,entities_in_object)
                end # add_top_plate
                #------------------------------------------------------
                def add_end_cap_right!
                    lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-3,1.5,thickness-1,width,0.5,1.5,270,entities_in_object)
                end # add_end_cap_right
                #------------------------------------------------------
                def add_end_cap_left!
                    lumber = SIP_builder.insert_object(SIP_2x,"End Cap",height-3,1.5,thickness-1,1.5,0.5,1.5,270,entities_in_object)
                end # add_end_cap_left
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup