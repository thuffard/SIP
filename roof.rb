module Sketchup
    module Extensions
        module SIP_structures
            # SIP_roof class represents the roofs in the model
            class SIP_roof < SIP_object
                attr_reader :exterior_layer,:interior_layer,:eave_overhang,:right_rake_overhang,:left_rake_overhang,:eave_style,:ceiling,:roof_thickness
                def post_initialize(**opts)
                    puts("Initializing SIP_roof subclass!")
                    @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                    @interior_layer = opts[:interior_layer] || default_interior_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                    @eave_overhang = opts[:eave_overhang] || default_eave_overhang
                    @right_rake_overhang = opts[:right_rake_overhang] || default_right_rake_overhang
                    @left_rake_overhang = opts[:left_rake_overhang] || default_left_rake_overhang
                    @eave_style = opts[:eave_style] || default_eave_style
                    @ceiling = opts[:ceiling] || default_ceiling 
                    @roof_thickness = opts[:roof_thickness] #|| default_roof_thickness
            
                    #set eave, ridge & pitch
                    if @ceiling.is_a?(Sketchup::Face)
                        puts("GOT FACE")
                    end # if
                    roof_corners = SIP_tools.corners(@ceiling)
                    #model = Sketchup.active_model
                    if parent.is_a?(Sketchup::ComponentInstance)
=begin                        
                        ceiling_parent = @ceiling.parent
                        entities = model.active_entities
                        entities = entities.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                        entities = entities.select {|entity| entity.definition.name == ceiling_parent.name}
                        parent = entities.first
=end                        
                        trans = parent.transformation
                        roof_corners.each {|point| point.transform! trans}
                    end # if

                    puts("Roof Face Corners:")
                    roof_corners = SIP_tools.sort_by_index(roof_corners,false,2)
                    SIP_draftsman.display_points_array(roof_corners)

                    if roof_corners.count == 4

                        @eave = [roof_corners[0],roof_corners[1]]
                        @ridge = [roof_corners[2],roof_corners[3]]
                    elsif roof_corners.count == 3
                        UI.messagebox("ERROR MESSAGE#{self}: THREE CORNER ROOF FACE WAS FOUND")
                    elsif roof_corners.count > 4
                        UI.messagebox("ERROR MESSAGE#{self}: ROOF HAS MORE THAT FOUR CORNERS")
                    end #if
                    case SIP_tools.roof_quadrant(eave,ridge)
                        when "NorthWest"
                            @eave = SIP_tools.sort_by_index(eave,true,0)
                            @ridge = SIP_tools.sort_by_index(ridge,true,0)
                        when "SouthEast"
                            @eave = SIP_tools.sort_by_index(eave,false,0)
                            @ridge = SIP_tools.sort_by_index(ridge,false,0)
                        when "NorthEast"
                            @eave = SIP_tools.sort_by_index(eave,true,0)
                            @ridge = SIP_tools.sort_by_index(ridge,true,0)
                        when "SouthWest"
                            @eave = SIP_tools.sort_by_index(eave,false,0)
                            @ridge = SIP_tools.sort_by_index(ridge,false,0)
                        when "Bottom"
                            @eave = SIP_tools.sort_by_index(eave,false,0)
                            @ridge = SIP_tools.sort_by_index(ridge,false,0)
                        when "Top"
                            @eave = SIP_tools.sort_by_index(eave,true,0)
                            @ridge = SIP_tools.sort_by_index(ridge,true,0)
                        when "Left"
                            @eave = SIP_tools.sort_by_index(eave,true,1)
                            @ridge = SIP_tools.sort_by_index(ridge,true,1)
                        when "Right"
                            @eave = SIP_tools.sort_by_index(eave,false,1)
                            @ridge = SIP_tools.sort_by_index(ridge,false,1)
                    end # case

                    puts("Eave:")
                    SIP_draftsman.display_points_array(@eave)

                    puts("Ridge:")
                    SIP_draftsman.display_points_array(@ridge)

                    @pitch = SIP_tools.pitch(@eave,@ridge)
                    puts("Roof pitch: #{@pitch.inch}:12''")

                end # post_initialize
                #------------------------------------------------------
                def pitch
                    @pitch
                end # pitch
                #------------------------------------------------------
                def default_pitch
                    raise NotImplementedError
                end # default_pitch
                #------------------------------------------------------
                def default_right_rake_overhang
                    if @object.volume>0
                        puts("Default Right Rake Overhang - Object exists: #{@object.volume}.")
                        return 0
                    else
                        puts("Getting defaults from SIP_DICTIONARY")
                        model = Sketchup.active_model
                        return model.get_attribute(SIP_DICTIONARY,RIGHT_RAKE_OVERHANG,)
                    end # if
                end # default_right_rake_overhang
                #------------------------------------------------------
                def default_left_rake_overhang
                    model = Sketchup.active_model
                    return model.get_attribute(SIP_DICTIONARY,LEFT_RAKE_OVERHANG,)
                end # default_left_rake_overhang
                #------------------------------------------------------
                def default_eave_overhang
                    model = Sketchup.active_model
                    return model.get_attribute(SIP_DICTIONARY,EAVE_OVERHANG,)
                end # default_eave_overhang
                #------------------------------------------------------
                def default_eave_style
                    SQUARE_CUT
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
                def ceiling
                    @ceiling
                end # ceiling
                #------------------------------------------------------
                def default_ceiling
                    puts("Default Ceiling")
                    faces = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
                    puts("Found #{faces.count} ceilings")
                    @ceiling = faces.first
                    if faces.count == 0
                        raise NotImplementedError
                    else
                        return @ceiling
                    end # if
                end # default_ceiling
                #------------------------------------------------------
                def ridge
                    @ridge
                end # ridge
                #------------------------------------------------------
                def eave
                    @eave
                end # eave
                #------------------------------------------------------
                def roof_thickness
                    @roof_thickness
                end # roof_thickness
                #------------------------------------------------------
                # SIP_roof class is the only SIP_object subclass to have
                # a thickness instance variable.
                def default_roof_thickness
                    points = front_corners_ordered
                    #puts("Front Thickness Point Array:")
                    #points.each {|point|
                    #    puts(point)
                    #}
                    front_start_point = points.first 
                    back_start_point = back_corners_ordered.first
                    #puts("Thickness Points: #{front_start_point}-#{back_start_point}")
                    return_value = front_start_point.distance(back_start_point)#back_start_point.y - front_start_point.y
                    puts("Thickness: #{return_value}")

                    return return_value


=begin
                    puts("Object Thickness: #{thickness}")
                    if thickness
                        puts("Default thickness: #{thickness}")
                        @roof_thickness = thickness
                    else
                        raise NotImplementedError
                    end # if
=end
                end # default_roof_thickness
                #------------------------------------------------------
                # returns a line perpendicular to the ridge starting at the
                # right end of the ridge in the plane defined by the ridge and eave
                def ridge_eave_right
                    start = SIP_tools.array_to_point(eave.first)
                    finish = SIP_tools.array_to_point(eave.last)
                    ridge_eave_right = (finish.project_to_line(SIP_tools.line(ridge.first,ridge.last))).to_a
                end # ridge_eave_right
                #------------------------------------------------------
                # returns a line perpendicular to the ridge starting at the
                # left end of the ridge in the plane defined by the ridge and eave
                def ridge_eave_left
                    start = SIP_tools.array_to_point(eave.first)
                    finish = SIP_tools.array_to_point(eave.last)
                    ridge_eave_left = (start.project_to_line(SIP_tools.line(ridge.first,ridge.last))).to_a
                end # ridge_eave_left
                #------------------------------------------------------
                # returns a line perpendicular to the eave starting at the
                # right end of the eave in the plane defined by the ridge and eave
                def eave_ridge_right
                    start = SIP_tools.array_to_point(ridge.first)
                    finish = SIP_tools.array_to_point(ridge.last)
                    eave_ridge_right = (finish.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a
                end # ridge_eave_right
                #------------------------------------------------------
                # returns a line perpendicular to the eave starting at the
                # left end of the eave in the plane defined by the ridge and eave
                def eave_ridge_left
                    start = SIP_tools.array_to_point(ridge.first)
                    finish = SIP_tools.array_to_point(ridge.last)
                    eave_ridge_left = (start.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a
                end # ridge_eave_left
                #------------------------------------------------------
                # returns the type of roof edge on the left side of the
                # roof.  Return values: FLUSH, HIP, VALLEY
                def left_type
                    eave_length = SIP_tools.distance_2pts(eave.first,eave.last)
                    ridge_length = SIP_tools.distance_2pts(ridge.first,ridge.last)
                    
                    #eave_center = SIP_tools.center_2pts(eave.first,eave.last)
                    ridge_center =  SIP_tools.center_2pts(ridge.first,ridge.last)

                    eave_projected_center = SIP_tools.array_to_point(ridge_center).project_to_line(SIP_tools.line(eave.first,eave.last))
                    #ridge_projects_center = SIP_tools.array_to_point(eave_center).project_to_line(SIP_tools.line(ridge.first,ridge.last))

                    if  SIP_tools.distance_2pts(eave.first,eave_projected_center)> ridge_length/2
                        @left_type = HIP
                        puts("Hip on left")
                    elsif SIP_tools.distance_2pts(eave.first,eave_projected_center) < ridge_length/2
                        @left_type = VALLEY
                        puts("Valley on left")
                    elsif
                        SIP_tools.distance_2pts(eave.first,eave_projected_center) == ridge_length/2
                        @left_type = FLUSH
                        puts("Flush Rake on Left")
                    end #if

                    return @left_type
                end # left_type
                #------------------------------------------------------
                # returns the type of roof edge on the right side of the
                # roof.  Return values: FLUSH, HIP, VALLEY
                def right_type
                    eave_length = SIP_tools.distance_2pts(eave.first,eave.last)
                    ridge_length = SIP_tools.distance_2pts(ridge.first,ridge.last)
                    
                    #eave_center = SIP_tools.center_2pts(eave.first,eave.last)
                    ridge_center =  SIP_tools.center_2pts(ridge.first,ridge.last)

                    eave_projected_center = SIP_tools.array_to_point(ridge_center).project_to_line(SIP_tools.line(eave.first,eave.last))
                    #ridge_projects_center = SIP_tools.array_to_point(eave_center).project_to_line(SIP_tools.line(ridge.first,ridge.last))

                    if  SIP_tools.distance_2pts(eave.last,eave_projected_center) > ridge_length/2
                        @right_type = HIP
                        puts("Hip on right")
                    elsif SIP_tools.distance_2pts(eave.last,eave_projected_center) < ridge_length/2
                        @right_type = VALLEY
                        puts("Valley on right")
                    elsif
                        SIP_tools.distance_2pts(eave.last,eave_projected_center) == ridge_length/2
                        @right_type = FLUSH
                        puts("Flush Rake on Right")
                    end #if
                    return @right_type
                end # right_type
                #------------------------------------------------------
                private def upper_left_angle_in_radians
                    adjacent = SIP_tools.distance_2pts(ridge_eave_left,ridge.first)
                    opposite = SIP_tools.distance_2pts(eave.first,ridge_eave_left)
                    @upper_left_angle_in_radians = Math.atan(opposite/adjacent)
                    puts("Upper Left Angle: = #{@upper_left_angle_in_radians.radians}")

                    return @upper_left_angle_in_radians                    
                end # upper_left_angle_in_radians
                #------------------------------------------------------
                private def upper_right_angle_in_radians
                    adjacent = SIP_tools.distance_2pts(ridge_eave_right,ridge.last)
                    opposite = SIP_tools.distance_2pts(eave.last,ridge_eave_right)
                    @upper_right_angle_in_radians = Math.atan(opposite/adjacent)             
                    puts("Upper Right Angle: = #{@upper_right_angle_in_radians.radians}")

                    return @upper_right_angle_in_radians
                end # upper_right_angle_in_radians
                #------------------------------------------------------
                def add_faces
                    #puts("Pitch: #{pitch}")
                    #puts("Eave overhang: #{@eave_overhang}")
                    #puts("Roof thickness: #{roof_thickness}")

                    eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
                    overhang_angle_in_radians = Math.acos(roof_thickness/ridge_plumb_hypot)
                    ridge_plumb_opposite = Math.sin(overhang_angle_in_radians)*ridge_plumb_hypot
                    puts("Eave overhang hypot: #{eave_overhang_hypot.inch}")
                    puts("Ridge plumb hypot: #{ridge_plumb_hypot.inch}")
                    puts("Overhang angle: #{overhang_angle_in_radians.radians}")
                    puts("Ridge plumb opposite: #{ridge_plumb_opposite.inch}")

                    # if the eave is plumb cut
                    if eave_style == SQUARE_CUT
                        eave_adjustment_y = 0
                        right_eave_adjustment_x = 0
                        left_eave_adjustment_x = 0
                    else
                        eave_adjustment_y = ridge_plumb_opposite
                        right_eave_adjustment_x = eave_adjustment_y/Math.tan(upper_right_angle_in_radians)
                        left_eave_adjustment_x = eave_adjustment_y/Math.tan(upper_left_angle_in_radians)
                    end # if


                    puts("Right Eave adjustment X: #{right_eave_adjustment_x.inch}")
                    puts("Left Eave adjustment X: #{left_eave_adjustment_x.inch}")
                    puts("Eave adjustment Y: #{eave_adjustment_y.inch}")

                    # left rake
                    case left_type
                    when FLUSH
                        left_eave_rake_extension = 0
                        left_ridge_extension = 0
                    when HIP
                        hypot_length = SIP_tools.distance_2pts(eave.first,ridge.first)
                        adjacent_length = SIP_tools.distance_2pts(eave.first,eave_ridge_left)
                        angle_in_radians = Math.acos(adjacent_length/hypot_length)
                        puts("ANGLE: #{angle_in_radians.radians}")
                        adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                        new_angle_in_radians = (90-angle_in_radians.radians).degrees
                        left_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                        left_eave_rake_extension = SIP_tools.eave_rake_extention(eave.first,ridge.first,eave_ridge_left,pitch,eave_overhang)                                        
                    when VALLEY
                        hypot_length = SIP_tools.distance_2pts(eave.first,ridge.first)
                        adjacent_length = SIP_tools.distance_2pts(eave.first,eave_ridge_left)
                        angle_in_radians = Math.acos(adjacent_length/hypot_length)
                        puts("ANGLE: #{angle_in_radians.radians}")
                        adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                        new_angle_in_radians = (90-angle_in_radians.radians).degrees
                        left_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                        left_eave_rake_extension = SIP_tools.eave_rake_extention(eave.first,ridge.first,eave_ridge_left,pitch,eave_overhang)                              

                        left_eave_rake_extension = -left_eave_rake_extension
                        left_ridge_extension = -left_ridge_extension
                    end # case
                    puts("Left Ridge Extension: #{left_ridge_extension}")
                    puts("Left Eave Rake Extension: #{left_eave_rake_extension}")

                    # right rake
                    case right_type 
                    when FLUSH
                        right_eave_rake_extension = 0
                        right_ridge_extension = 0
                    when HIP
                        hypot_length = SIP_tools.distance_2pts(eave.last,ridge.last)
                        adjacent_length = SIP_tools.distance_2pts(eave.last,eave_ridge_right)
                        angle_in_radians = Math.acos(adjacent_length/hypot_length)
                        adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                        new_angle_in_radians = (90-angle_in_radians.radians).degrees
                        right_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                        right_eave_rake_extension = SIP_tools.eave_rake_extention(eave.last,ridge.last,eave_ridge_right,pitch,eave_overhang)
                    when VALLEY
                        hypot_length = SIP_tools.distance_2pts(eave.last,ridge.last)
                        adjacent_length = SIP_tools.distance_2pts(eave.last,eave_ridge_right)
                        angle_in_radians = Math.acos(adjacent_length/hypot_length)
                        adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                        new_angle_in_radians = (90-angle_in_radians.radians).degrees
                        right_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                        right_eave_rake_extension = SIP_tools.eave_rake_extention(eave.last,ridge.last,eave_ridge_right,pitch,eave_overhang)

                        right_eave_rake_extension = -(right_eave_rake_extension)
                        right_ridge_extension = -(right_ridge_extension)
                    end # case
                    puts("Right Ridge Extension: #{right_ridge_extension}")
                    puts("Right Eave Rake Extension: #{right_eave_rake_extension}")

                    # add Ceiling
                    ceiling_pts = []

                    case right_type 
                        when VALLEY                
                            ceiling_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension,-eave_overhang_hypot,0]

                            ceiling_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last)+SIP_tools.distance_2pts(ridge_eave_right,ridge.last),SIP_tools.distance_2pts(eave.last,ridge_eave_right),0]
                        when HIP
                            ceiling_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension,-eave_overhang_hypot,0]

                            ceiling_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_right),SIP_tools.distance_2pts(eave_ridge_right,ridge.last),0]
                        when FLUSH
                            ceiling_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang,-eave_overhang_hypot,0]

                            ceiling_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last),SIP_tools.distance_2pts(eave.last,ridge.last),0]
                    end # case
                    case left_type
                        when VALLEY
                            ceiling_pts[0] = [-left_rake_overhang-left_eave_rake_extension,-eave_overhang_hypot,0]

                            ceiling_pts[3] = [-left_rake_overhang-SIP_tools.distance_2pts(ridge_eave_left,ridge.first),SIP_tools.distance_2pts(eave.first,ridge_eave_left),0]
                        when HIP
                            ceiling_pts[0] = [-left_rake_overhang-left_eave_rake_extension,-eave_overhang_hypot,0]

                            ceiling_pts[3] = [-left_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left),SIP_tools.distance_2pts(eave_ridge_left,ridge.first),0]
                        when FLUSH
                            ceiling_pts[0] = [-left_rake_overhang,-eave_overhang_hypot,0]

                            ceiling_pts[3] = [-left_rake_overhang,SIP_tools.distance_2pts(eave.first,ridge.first),0]
                    end # case
                    puts("Bottom Skin:")
                    SIP_draftsman.display_points_array(ceiling_pts)
                    
                    face = entities_in_object.add_face ceiling_pts
                    face.set_attribute SIP_DICTIONARY, TYPE, INTERIOR_FACE
                    face.layer = SIP_tools.add_layer("1 - Ceiling")
                    SIP_painter.add_materials(face,"in_roof",true)
                    


                    # add Roof
                    roof_pts = []

                    case right_type 
                        when VALLEY
                            roof_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension+right_ridge_extension+right_eave_adjustment_x,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last)+SIP_tools.distance_2pts(ridge_eave_right,ridge.last),SIP_tools.distance_2pts(eave.last,ridge_eave_right)+ridge_plumb_opposite,roof_thickness]
                        when HIP
                            roof_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang+right_eave_rake_extension+right_ridge_extension-right_eave_adjustment_x,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_right),SIP_tools.distance_2pts(eave_ridge_right,ridge.last)+ridge_plumb_opposite,roof_thickness] 
                        when FLUSH
                            roof_pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last),SIP_tools.distance_2pts(eave.last,ridge.last)+ridge_plumb_opposite,roof_thickness]
                    end # case
                    case left_type
                        when VALLEY
                            roof_pts[0] = [-left_rake_overhang-left_eave_rake_extension-left_ridge_extension-left_eave_adjustment_x,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[3] = [-left_rake_overhang-SIP_tools.distance_2pts(ridge_eave_left,ridge.first),SIP_tools.distance_2pts(eave.first,ridge_eave_left)+ridge_plumb_opposite,roof_thickness]
                        when HIP
                            roof_pts[0] = [-left_rake_overhang-left_eave_rake_extension-left_ridge_extension+left_eave_adjustment_x,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[3] = [-left_rake_overhang+SIP_tools.distance_2pts(eave.first,eave_ridge_left),SIP_tools.distance_2pts(eave_ridge_left,ridge.first)+ridge_plumb_opposite,roof_thickness]
                        when FLUSH
                            roof_pts[0] = [-left_rake_overhang,-eave_overhang_hypot+eave_adjustment_y,roof_thickness]

                            roof_pts[3] = [-left_rake_overhang,SIP_tools.distance_2pts(eave.first,ridge.first)+ridge_plumb_opposite,roof_thickness]
                    end # case

                puts("Top Skin:")
                SIP_draftsman.display_points_array(roof_pts)

                face = entities_in_object.add_face roof_pts
                face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                face.layer = SIP_tools.add_layer("1 - Roof")
                SIP_painter.add_materials(face,"ex_roof",true)


                # add fascia
                pts = []
                pts[0] = ceiling_pts[0]
                pts[1] = ceiling_pts[1]
                pts[2] = roof_pts[1]
                pts[3] = roof_pts[0]
                puts("Fascia:")
                SIP_draftsman.display_points_array(roof_pts)
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "fascia"
                face.layer = SIP_tools.add_layer("1 - Roof")
                SIP_painter.add_materials(face,"side_roof",true)
                
                # add left rake
                pts[0] = ceiling_pts[0]
                pts[1] = ceiling_pts[3]
                pts[2] = roof_pts[3]
                pts[3] = roof_pts[0]
                puts("Left Rake:")
                SIP_draftsman.display_points_array(roof_pts)
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "left rake"
                face.layer = SIP_tools.add_layer("1 - Roof")
                SIP_painter.add_materials(face,"side_roof",true)

                # add right rake
                pts[0] = ceiling_pts[1]
                pts[1] = ceiling_pts[2]
                pts[2] = roof_pts[2]
                pts[3] = roof_pts[1]
                puts("Right Rake:")
                SIP_draftsman.display_points_array(roof_pts)
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "right rake"
                face.layer = SIP_tools.add_layer("1 - Roof")
                SIP_painter.add_materials(face,"side_roof",true)

                # add ridge
                puts("Ridge:")
                SIP_draftsman.display_points_array(roof_pts)
                pts[0] = ceiling_pts[2]
                pts[1] = ceiling_pts[3]
                pts[2] = roof_pts[3]
                pts[3] = roof_pts[2]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "ridge"
                face.layer = SIP_tools.add_layer("1 - Roof")
                SIP_painter.add_materials(face,"side_roof",true)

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
                def fill_with_panels!(orientation)
                    #add SIP panels

                    eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,eave_overhang)
                   
                    if orientation = VERTICAL
                        denom = (STANDARD_SPACING)/12
                        width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                        height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot
                        number_of_panels = SIP_tools.panels_in(width/12,denom)
                        whole_panels = number_of_panels[0]
                        fractional_panel = number_of_panels[1]
                        if fractional_panel < 0.25
                            fractional_panel = 0
                        end # if
                    

                        if whole_panels > 0 then
                            #add panel
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",EIGHT_FOOT_PANEL,height,roof_thickness,-left_rake_overhang,-eave_overhang_hypot,roof_thickness,270,0,0,entities_in_object)

                            #add block splines
                            lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",height-TWO_BY_THICKNESS,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+STANDARD_SPACING+BS_OFFSET,-eave_overhang_hypot+TWO_BY_THICKNESS,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

                        end # if
                        panel_number = 1
                        while panel_number < whole_panels
                            #add  panel
                            new_panel = SIP_builder.add_roof_panel_next_to_current(panel,"Right",EIGHT_FOOT_PANEL)
                            panel = new_panel
                            #add block splines
                            lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",height-TWO_BY_THICKNESS,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+((panel_number+1)*STANDARD_SPACING)+BS_OFFSET,-eave_overhang_hypot+TWO_BY_THICKNESS,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

                            panel_number +=1
                        end # while
                        if fractional_panel >= 0.25
                            if whole_panels > 0
                                panel = SIP_builder.add_roof_panel_next_to_current(panel,"Right",fractional_panel*12)
                            elsif whole_panels == 0
                                panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel*12,height,roof_thickness,-left_rake_overhang,-eave_overhang_hypot,roof_thickness,270,0,0,entities_in_object)
                            end # if
                        elsif # ERROR MESSAGE
                            UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                        end #if
                    end # if
                end # fill_with_panels
                #------------------------------------------------------
                def add_fascia_end_cap!
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,eave_overhang)

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"End Cap",pts,roof_thickness-1,-left_rake_overhang,-eave_overhang_hypot,roof_thickness-SKIN_THICKNESS,270,0,entities_in_object)
                end # add_fascia_blocking
                #------------------------------------------------------
                def add_top_plate!
                    lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,TWO_BY_THICKNESS,roof_thickness-1,0,0.5,height-TWO_BY_THICKNESS,0,entities_in_object)
                end # add_top_plate
                #------------------------------------------------------
                def add_end_cap_right!
                    eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,eave_overhang)
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
                    overhang_angle_in_radians = Math.acos(roof_thickness/ridge_plumb_hypot)
                    ridge_plumb_opposite = Math.sin(overhang_angle_in_radians)*ridge_plumb_hypot
                    lumber_offset = TWO_BY_THICKNESS - (pitch/12)*SKIN_THICKNESS

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.last,ridge.last)-lumber_offset+eave_overhang_hypot,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.last,ridge.last)-lumber_offset+eave_overhang_hypot,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    puts("Initial 2x Face:")
                    SIP_draftsman.display_points_array(pts)

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"End Cap",pts,roof_thickness-1,SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang,TWO_BY_THICKNESS-eave_overhang_hypot,roof_thickness-SKIN_THICKNESS,270,90,entities_in_object)
                end # add_end_cap_right
                #------------------------------------------------------
                def add_end_cap_left!
                    eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,eave_overhang)
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
                    overhang_angle_in_radians = Math.acos(roof_thickness/ridge_plumb_hypot)
                    ridge_plumb_opposite = Math.sin(overhang_angle_in_radians)*ridge_plumb_hypot
                    lumber_offset = TWO_BY_THICKNESS - (pitch/12)*SKIN_THICKNESS

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.last,ridge.last)-lumber_offset+eave_overhang_hypot,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.last,ridge.last)-lumber_offset+eave_overhang_hypot,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    puts("Initial 2x Face:")
                    SIP_draftsman.display_points_array(pts)

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"End Cap",pts,roof_thickness-1,-left_rake_overhang+TWO_BY_THICKNESS,TWO_BY_THICKNESS-eave_overhang_hypot,roof_thickness-SKIN_THICKNESS,270,90,entities_in_object)
                end # add_end_cap_left
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup