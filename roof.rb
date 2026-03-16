module TLH_Structures_LLC
    module SIP_structures
        # SIP_roof class represents the roofs in the model
        class SIP_roof < SIP_object
            attr_reader :exterior_layer,:interior_layer,:eave_overhang,:right_rake_overhang,:left_rake_overhang,:eave_style,:ridge_overhang,:ridge_style,:ceiling,:roof_thickness
            def post_initialize(opts) # **
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
                @right_rake_overhang = opts[:right_rake_overhang] || default_right_rake_overhang
                @left_rake_overhang = opts[:left_rake_overhang] || default_left_rake_overhang
                @eave_overhang = opts[:eave_overhang] || default_eave_overhang
                @eave_style = opts[:eave_style] 
                if @eave_style.nil? 
                    default_eave_style
                end # if
                @ridge_overhang = opts[:ridge_overhang] || default_ridge_overhang
                @ridge_style = opts[:ridge_style] 
                if @ridge_style.nil? 
                    default_ridge_style
                end # if
                @ceiling = opts[:ceiling] || default_ceiling 
                @roof_thickness = opts[:roof_thickness] || default_roof_thickness
                puts("Initializing Right Rake Overhang: #{@right_rake_overhang}") if DEBUG
                puts("Initializing Left Rake Overhang: #{@left_rake_overhang}") if DEBUG
                puts("Initializing Eave Overhang: #{@eave_overhang}") if DEBUG
                puts("Initializing Eave Style: #{@eave_style}") if DEBUG
                puts("Initializing Ridge Overhang: #{@ridge_overhang}") if DEBUG
                puts("Initializing Ridge Style: #{@ridge_style}") if DEBUG
                puts("Initializing Roof Thickness: #{@roof_thickness.inch}") if DEBUG
        
                #set eave, ridge & pitch
                roof_corners = SIP_tools.corners(@ceiling)
                if parent.is_a?(Sketchup::ComponentInstance)
                    trans = parent.transformation
                    roof_corners.each {|point| point.transform! trans}
                end # if

                roof_corners = SIP_tools.sort_by_index(roof_corners,false,2)

                if roof_corners.count == 4
                    @eave = [roof_corners[0],roof_corners[1]]
                    @ridge = [roof_corners[2],roof_corners[3]]
                elsif roof_corners.count == 3
                    UI.messagebox("ERROR MESSAGE#{self}: THREE CORNER ROOF FACE WAS FOUND.  PANELS AND LUMBER MUST BE INSERTED MANUALLY")
                elsif roof_corners.count > 4
                    UI.messagebox("ERROR MESSAGE#{self}: ROOF HAS MORE THAT FOUR CORNERS.  PANELS AND LUMBER MUST BE INSERTED MANUALLY")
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

                puts("Eave:") if DEBUG
                SIP_draftsman.display_points_array(@eave) if DEBUG

                puts("Ridge:") if DEBUG
                SIP_draftsman.display_points_array(@ridge) if DEBUG

                @pitch = SIP_tools.pitch(@eave,@ridge)
                puts("Roof pitch: #{@pitch.inch}:12''") if DEBUG
                puts("Roof pitch: #{pitch.inch}:12''")  if DEBUG
            end # post_initialize
            #------------------------------------------------------
            def pitch
                SIP_tools.pitch(@eave,@ridge)
                #@pitch
            end # pitch
            #------------------------------------------------------
            def default_pitch
                raise NotImplementedError
            end # default_pitch
            #------------------------------------------------------
            def default_right_rake_overhang
                if @object.volume>0
                    return 0
                else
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
                return model.get_attribute(SIP_DICTIONARY,EAVE_OVERHANG,12.0)
            end # default_eave_overhang
            #------------------------------------------------------
            def default_ridge_overhang
                model = Sketchup.active_model
                return model.get_attribute(SIP_DICTIONARY,RIDGE_OVERHANG,0.0)
            end # default_ridge_overhang
            #------------------------------------------------------
            def ridge_style
                @ridge_style
            end # ridge_style
            #------------------------------------------------------
            def default_ridge_style
                model = Sketchup.active_model
                @ridge_style = model.get_attribute(SIP_DICTIONARY,RIDGE_STYLE)

                return @ridge_style
            end # default_ridge_style
            #------------------------------------------------------
            def eave_style
                @eave_style
            end # eave_style
            #------------------------------------------------------
            def default_eave_style
                model = Sketchup.active_model
                @eave_style = model.get_attribute(SIP_DICTIONARY,EAVE_STYLE)

                return @eave_style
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
                faces = entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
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
                front_start_point = corners_ordered(EXTERIOR_FACE).first 
                back_start_point = corners_ordered(INTERIOR_FACE).first
                return_value = front_start_point.distance(back_start_point)

                return return_value
            end # default_roof_thickness
            #------------------------------------------------------
            # returns an array point defined by the intersection of ridge line
            # and a line perpendicular to the eave in the plane defined by the 
            # ridge and eave and starting at the right end point of the eave.
            def ridge_eave_right
                start = SIP_tools.array_to_point(eave.first)
                finish = SIP_tools.array_to_point(eave.last)
                ridge_eave_right = (finish.project_to_line(SIP_tools.line(ridge.first,ridge.last))).to_a
            end # ridge_eave_right
            #------------------------------------------------------
            # returns an array point defined by the intersection of ridge line
            # and a line perpendicular to the eave in the plane defined by the 
            # ridge and eave and starting at the left end point of the eave.
            def ridge_eave_left
                start = SIP_tools.array_to_point(eave.first)
                finish = SIP_tools.array_to_point(eave.last)
                ridge_eave_left = (start.project_to_line(SIP_tools.line(ridge.first,ridge.last))).to_a
            end # ridge_eave_left
            #------------------------------------------------------
            # returns an array point defined by the intersection of eave line
            # and a line perpendicular to the ridge in the plane defined by the 
            # ridge and eave and starting at the right end point of the ridge.
            def eave_ridge_right
                start = SIP_tools.array_to_point(ridge.first)
                finish = SIP_tools.array_to_point(ridge.last)
                eave_ridge_right = (finish.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a
            end # ridge_eave_right
            #------------------------------------------------------
            # returns an array point defined by the intersection of eave line
            # and a line perpendicular to the ridge in the plane defined by the 
            # ridge and eave and starting at the left end point of the ridge.
            def eave_ridge_left
                start = SIP_tools.array_to_point(ridge.first)
                finish = SIP_tools.array_to_point(ridge.last)
                eave_ridge_left = (start.project_to_line(SIP_tools.line(eave.first,eave.last))).to_a
            end # ridge_eave_left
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
                    puts("Hip on left") if DEBUG
                elsif SIP_tools.distance_2pts(eave.first,eave_projected_center) < ridge_length/2
                    @left_type = VALLEY
                    puts("Valley on left") if DEBUG
                elsif
                    SIP_tools.distance_2pts(eave.first,eave_projected_center) == ridge_length/2
                    @left_type = FLUSH
                    puts("Flush Rake on Left") if DEBUG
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
                    puts("Hip on right") if DEBUG
                elsif SIP_tools.distance_2pts(eave.last,eave_projected_center) < ridge_length/2
                    @right_type = VALLEY
                    puts("Valley on right") if DEBUG
                elsif
                    SIP_tools.distance_2pts(eave.last,eave_projected_center) == ridge_length/2
                    @right_type = FLUSH
                    puts("Flush Rake on Right") if DEBUG
                end #if
                return @right_type
            end # right_type
            #------------------------------------------------------
            private def upper_left_angle_in_radians
                adjacent = SIP_tools.distance_2pts(ridge_eave_left,ridge.first)
                opposite = SIP_tools.distance_2pts(eave.first,ridge_eave_left)
                @upper_left_angle_in_radians = Math.atan(opposite/adjacent)
                #puts("Upper Left Angle: = #{@upper_left_angle_in_radians.radians}") if DEBUG

                return @upper_left_angle_in_radians                    
            end # upper_left_angle_in_radians
            #------------------------------------------------------
            private def upper_right_angle_in_radians
                adjacent = SIP_tools.distance_2pts(ridge_eave_right,ridge.last)
                opposite = SIP_tools.distance_2pts(eave.last,ridge_eave_right)
                @upper_right_angle_in_radians = Math.atan(opposite/adjacent)             
                #puts("Upper Right Angle: = #{@upper_right_angle_in_radians.radians}") if DEBUG

                return @upper_right_angle_in_radians
            end # upper_right_angle_in_radians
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
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)
                ridge_plumb_opposite = SIP_tools.pitch_opposite(pitch,roof_thickness)

                # if ridge is square cut
                if ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0
                    ridge_plumb_opposite = 0
                end # if
                puts("Ridge overhang hypot: #{ridge_overhang_hypot.inch}") if DEBUG
                puts("Eave overhang hypot: #{eave_overhang_hypot.inch}") if DEBUG
                puts("Ridge plumb hypot: #{ridge_plumb_hypot.inch}") if DEBUG
                puts("Ridge plumb opposite: #{ridge_plumb_opposite.inch}") if DEBUG
                puts("Plumb angle: #{plumb_angle_in_radians.radians}") if DEBUG

                # if the eave is square cut
                if eave_style == SQUARE_CUT
                    eave_adjustment_y = 0
                    right_eave_adjustment_x = 0
                    left_eave_adjustment_x = 0
                else # if plumb cut
                    eave_adjustment_y = SIP_tools.pitch_opposite(pitch,roof_thickness)
                    right_eave_adjustment_x = eave_adjustment_y/Math.tan(upper_right_angle_in_radians)
                    left_eave_adjustment_x = eave_adjustment_y/Math.tan(upper_left_angle_in_radians)
                end # if

                puts("Right Eave adjustment X: #{right_eave_adjustment_x.inch}") if DEBUG
                puts("Left Eave adjustment X: #{left_eave_adjustment_x.inch}") if DEBUG
                puts("Eave adjustment Y: #{eave_adjustment_y.inch}") if DEBUG

                # left rake
                case left_type
                when FLUSH
                    left_eave_rake_extension = 0
                    left_ridge_extension = 0
                when HIP
                    hypot_length = SIP_tools.distance_2pts(eave.first,ridge.first)
                    adjacent_length = SIP_tools.distance_2pts(eave.first,eave_ridge_left)
                    angle_in_radians = Math.acos(adjacent_length/hypot_length)
                    puts("HIP ANGLE: #{angle_in_radians.radians}") if DEBUG
                    adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                    new_angle_in_radians = (90-angle_in_radians.radians).degrees
                    left_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                    left_eave_rake_extension = SIP_tools.eave_rake_extention(eave.first,ridge.first,eave_ridge_left,pitch,eave_overhang)                                        
                when VALLEY
                    hypot_length = SIP_tools.distance_2pts(eave.first,ridge.first)
                    adjacent_length = SIP_tools.distance_2pts(eave.first,eave_ridge_left)
                    angle_in_radians = Math.acos(adjacent_length/hypot_length)
                    puts("VALLEY ANGLE: #{angle_in_radians.radians}") if DEBUG
                    adjacent = Math.cos(angle_in_radians)*ridge_plumb_opposite
                    new_angle_in_radians = (90-angle_in_radians.radians).degrees
                    left_ridge_extension = adjacent/Math.cos(new_angle_in_radians)

                    left_eave_rake_extension = SIP_tools.eave_rake_extention(eave.first,ridge.first,eave_ridge_left,pitch,eave_overhang)                              

                    left_eave_rake_extension = -left_eave_rake_extension
                    left_ridge_extension = -left_ridge_extension
                end # case
                puts("Left Ridge Extension: #{left_ridge_extension}") if DEBUG
                puts("Left Eave Rake Extension: #{left_eave_rake_extension}") if DEBUG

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
                puts("Right Ridge Extension: #{right_ridge_extension}") if DEBUG
                puts("Right Eave Rake Extension: #{right_eave_rake_extension}") if DEBUG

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

                        ceiling_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last),SIP_tools.distance_2pts(eave.last,ridge.last)+ridge_overhang_hypot,0] # added  to y "+ridge_overhang_hypot"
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

                        ceiling_pts[3] = [-left_rake_overhang,SIP_tools.distance_2pts(eave.first,ridge.first)+ridge_overhang_hypot,0] # added  to y "+ridge_overhang_hypot"
                end # case
                
                face = entities_in_object.add_face ceiling_pts
                face.set_attribute SIP_DICTIONARY, TYPE, INTERIOR_FACE
                face.layer = SIP_tools.add_layer("1 - Ceiling")
                SIP_painter.add_materials(face,"in_roof",false)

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

                        roof_pts[2] = [right_rake_overhang+SIP_tools.distance_2pts(eave.first,eave.last),SIP_tools.distance_2pts(eave.last,ridge.last)+ridge_plumb_opposite+ridge_overhang_hypot,roof_thickness] # added  to y "+ridge_overhang_hypot"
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

                        roof_pts[3] = [-left_rake_overhang,SIP_tools.distance_2pts(eave.first,ridge.first)+ridge_plumb_opposite+ridge_overhang_hypot,roof_thickness] # added  to y "+ridge_overhang_hypot"
                end # case

            face = entities_in_object.add_face(roof_pts)
            face.set_attribute(SIP_DICTIONARY, TYPE, "exterior")
            face.layer = SIP_tools.add_layer("1 - Roof")
            SIP_painter.add_materials(face,"ex_roof",true)

            # add fascia
            pts = []
            pts[0] = ceiling_pts[0]
            pts[1] = ceiling_pts[1]
            pts[2] = roof_pts[1]
            pts[3] = roof_pts[0]
            face = entities_in_object.add_face(pts)
            face.set_attribute(SIP_DICTIONARY, TYPE, "fascia")
            face.layer = SIP_tools.add_layer("1 - Roof")
            SIP_painter.add_materials(face,"side_roof",true)
            
            # add left rake
            pts[0] = ceiling_pts[0]
            pts[1] = ceiling_pts[3]
            pts[2] = roof_pts[3]
            pts[3] = roof_pts[0]
            face = entities_in_object.add_face pts
            face.set_attribute SIP_DICTIONARY, TYPE, "left rake"
            face.layer = SIP_tools.add_layer("1 - Roof")
            SIP_painter.add_materials(face,"side_roof",true)

            # add right rake
            pts[0] = ceiling_pts[1]
            pts[1] = ceiling_pts[2]
            pts[2] = roof_pts[2]
            pts[3] = roof_pts[1]
            face = entities_in_object.add_face pts
            face.set_attribute SIP_DICTIONARY, TYPE, "right rake"
            face.layer = SIP_tools.add_layer("1 - Roof")
            SIP_painter.add_materials(face,"side_roof",true)

            # add ridge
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
            def fill_with_panels_vertical!(default_panel_width)

                if default_panel_width == "8ft"
                    panel_width = EIGHT_FOOT_PANEL
                    number_of_vert_chases = 2
#                    default_chase_spacing = 48
                else
                    panel_width = FOUR_FOOT_PANEL
                    number_of_vert_chases = 1
 #                   default_chase_spacing = 24
                end # if

                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is plumb cut
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
                    ridge_plumb_opposite = Math.sin(plumb_angle_in_radians)*ridge_plumb_hypot
                    top_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    top_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    ridge_echase_offset = SIP_tools.pitch_opposite(pitch,roof_thickness/2)
                elsif ridge_style == SQUARE_CUT
                    ridge_plumb_hypot = 0.0
                    ridge_plumb_opposite = 0.0
                    top_plumb_offset = 0.0
                    top_two_by_offset = TWO_BY_THICKNESS
                    ridge_echase_offset = 0.0
                end # if

                # if eave is plumb cut
                if eave_style == PLUMB_CUT
                    bottom_plumb_offset = (pitch/12)*SKIN_THICKNESS
                    bottom_two_by_offset = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    eave_echase_offset = SIP_tools.pitch_opposite(pitch,roof_thickness/2)
                elsif eave_style == SQUARE_CUT
                    bottom_plumb_offset = 0.0
                    bottom_two_by_offset = TWO_BY_THICKNESS
                    eave_echase_offset = 0.0
                end # if

                # calculate width and height of roof based on overhangs
                width = SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang
                height = SIP_tools.distance_2pts(eave.first,ridge.first)+eave_overhang_hypot+ridge_overhang_hypot
                bs_height = height-bottom_plumb_offset-bottom_two_by_offset+top_plumb_offset

                if ridge_overhang > 0
                    bs_height = bs_height-top_two_by_offset
                end # if
                bs_y_offset = -eave_overhang_hypot+bottom_plumb_offset+bottom_two_by_offset

                # calculate the number of hotizontal panels in roof
                denom_horizontal = (panel_width + GAP)/12 # (STANDARD_SPACING)/12
                number_of_panels_horizontal = SIP_tools.panels_in(width/12,denom_horizontal)
                whole_panels_horizontal = number_of_panels_horizontal[0]
                fractional_panel_horizontal = number_of_panels_horizontal[1]
                puts("Whole Panels Horizontal: #{whole_panels_horizontal}") #if DEBUG
                puts("Fractional panel horizontal: #{fractional_panel_horizontal}") #if DEBUG
                if (fractional_panel_horizontal < FRACTIONAL_MIN) && (fractional_panel_horizontal > 0)
                    fractional_panel_horizontal = 0.0
                    UI.messagebox("ERROR MESSAGE #{self}: A VERTICAL ROW OF PANELS LESS THAN 3'' WILL NOT BE ADDED.  PLEASE HANDLE MANUALLY WITH A STRETCH SPLINE.")
                end # if

                # calculate the number of vertical rows of panels (zero equals one row)
                denom_veritcal = (LONG_SPACING)/12
                number_of_panels_veritcal = SIP_tools.panels_in(height/12,denom_veritcal)
                whole_panels_veritcal = number_of_panels_veritcal[0]
                fractional_panel_veritcal = number_of_panels_veritcal[1]
                puts("Whole Panels Vertical: #{whole_panels_veritcal}") #if DEBUG
                puts("Fractional panel vertical: #{(fractional_panel_veritcal*12).inch}") #if DEBUG
                puts("Net panel: #{(fractional_panel_veritcal*12+ridge_plumb_opposite).inch}") #if DEBUG
                if (fractional_panel_veritcal < FRACTIONAL_MIN) && (fractional_panel_veritcal > 0)
                    fractional_panel_veritcal = 0.0
                    whole_panels_veritcal = whole_panels_veritcal - 1
                    UI.messagebox("ERROR MESSAGE #{self}: A HORIZONTAL ROW OF PANELS LESS THAN 3'' WILL NOT BE ADDED.  PLEASE HANDLE MANUALLY WITH A STRETCH SPLINE.")
                elsif (fractional_panel_veritcal>0) && (fractional_panel_veritcal > ((TWENTY_FOUR_FOOT_PANEL-ridge_plumb_opposite)/12)) && (ridge_style == PLUMB_CUT)
                    UI.messagebox("ERROR MESSAGE #{self}: THE RIDGE PANELS WILL NOT BE BEVELED BECAUSE THE BEVEL WOULD MAKE THE PANEL GREATER THAT 24'.")
                    #ridge_style = SQUARE_CUT
                end # if
                
                # add SIP panels
                # keep an array of added panels
                panels = []
                row_count = 0
                column_count = 0
                panel_count = 0
                while row_count <= whole_panels_veritcal
                    column_count = 0
                    puts("Row count: #{row_count} of #{whole_panels_veritcal} |#{fractional_panel_veritcal} rows") #if DEBUG
                    if whole_panels_horizontal > 0
                        # add first panels
                        if row_count == whole_panels_veritcal && fractional_panel_veritcal != 0 # insert first panel if only one row or top row of multi-row roof
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",panel_width,fractional_panel_veritcal*12,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+LONG_SPACING*row_count,roof_thickness,270,0,0,entities_in_object) #EIGHT_FOOT_PANEL
                        else # insert first panel if more than one row and not top row
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",panel_width,TWENTY_FOUR_FOOT_PANEL,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+LONG_SPACING*row_count,roof_thickness,270,0,0,entities_in_object) #EIGHT_FOOT_PANEL
                        end # if

                        panels[panel_count] = panel
                        puts("Column count 1: #{column_count} of #{whole_panels_horizontal} |#{fractional_panel_horizontal} columns") #if DEBUG

                        # add echases starting at 2' offset of the panel
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V1_OFFSET,-eave_overhang_hypot+eave_echase_offset,roof_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        if number_of_vert_chases == 2
                            center = Geom::Point3d.new(-left_rake_overhang+CHASE_V2_OFFSET,-eave_overhang_hypot+eave_echase_offset,roof_thickness/2)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        end # if

                        if row_count == 0
                            # add block splines
                            lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+STANDARD_SPACING+BS_OFFSET,bs_y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                            # mitre end if needed
                            lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians)if ridge_style == PLUMB_CUT
                            lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians)if eave_style == PLUMB_CUT
                        end # if
                        panel_count += 1
                        column_count += 1
                    end # if
                    while column_count < whole_panels_horizontal
                        # add subsequent panels
                        panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,panel_width) #EIGHT_FOOT_PANEL)
                        panels[panel_count] = panel
                        puts("Column count 2: #{column_count} of #{whole_panels_horizontal} |#{fractional_panel_horizontal} columns") #if DEBUG

                        # add echases starting at 2' offset of the panel
                        center = Geom::Point3d.new(-left_rake_overhang+CHASE_V1_OFFSET+((column_count)*panel_width),-eave_overhang_hypot+eave_echase_offset,roof_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        if number_of_vert_chases == 2
                            center = Geom::Point3d.new(-left_rake_overhang+CHASE_V2_OFFSET+((column_count)*panel_width),-eave_overhang_hypot+eave_echase_offset,roof_thickness/2)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")
                        end # if

                        if row_count == 0
                            if not((fractional_panel_horizontal == 0) && (column_count == whole_panels_horizontal-1))
                            # add block splines if first pass through
                                lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+((panel_count+1)*STANDARD_SPACING)+BS_OFFSET,bs_y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
                                lumber.mitre_bs!(TOP_FACE,plumb_angle_in_radians.radians)if ridge_style == PLUMB_CUT
                                lumber.mitre_bs!(BOTTOM_FACE,plumb_angle_in_radians.radians)if eave_style == PLUMB_CUT
                            end # if
                        end # if
                        
                        panel_count += 1
                        column_count += 1
                    end # while
                    if (fractional_panel_horizontal >= FRACTIONAL_MIN) # && (fractional_panel_horizontal > 0)
                        # add fractional panel
                        if whole_panels_horizontal > 0 # add a fractional panel to the right (same height).  Multiple columns
                            panel = SIP_builder.add_roof_panel_next_to_current(panel,COPY_TO_RIGHT,fractional_panel_horizontal*12)
                        elsif whole_panels_horizontal == 0 # only one column wide so add a factional panel
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,height,roof_thickness,-left_rake_overhang,-eave_overhang_hypot,roof_thickness,270,0,0,entities_in_object)
                        end # if

                        # add echase in center of fractional panel
                        center = Geom::Point3d.new(-left_rake_overhang+panel.width/2+((column_count)*panel_width),-eave_overhang_hypot+eave_echase_offset,roof_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height+ridge_echase_offset-eave_echase_offset,orientation:CHASE_IN_ROOF,type:"Roof Chase")

                        panels[panel_count] = panel
                        puts("Column count: #{column_count} of #{whole_panels_horizontal} |.#{fractional_panel_horizontal} columns") if DEBUG
                        panel_count += 1
                    end #if
                    row_count += 1
                end # while
                
                total_panels = panels.count
                if fractional_panel_horizontal == 0
                    fractional_panel_count = 0 
                else
                    fractional_panel_count = 1
                end # if
                puts("Total Panels Added: #{total_panels}") if DEBUG
                puts("Whole Panels Horizontal: #{whole_panels_horizontal}") if DEBUG
                puts("Fractional Panel Count: #{fractional_panel_count}") if DEBUG

                # bevel ridge row of panels if called for
                last_row_of_panels = panels[(total_panels-whole_panels_horizontal-fractional_panel_count)..(total_panels-1)]
                puts("Bevel #{last_row_of_panels.count} in the top row out of a total of #{total_panels} panels.") if DEBUG
                first_row_of_panels = panels[0..(whole_panels_horizontal-1+fractional_panel_count)]
                if ridge_style == PLUMB_CUT
                    last_row_of_panels.each {|panel|
                        puts("Beveling #{panel.definition_name}") if DEBUG
                        panel.bevel_panel!(TOP_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
                # bevel ridge row of panels if called for
                if eave_style == PLUMB_CUT
                    first_row_of_panels.each {|panel|
                        panel.bevel_panel!(BOTTOM_FACE,plumb_angle_in_radians.radians)
                    } # each
                end # if
            end # fill_with_panels_vertical!
            #------------------------------------------------------
            def fill_with_panels_horizontal!(default_panel_width)
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is square cut
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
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
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,fractional_panel_veritcal*12,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+STANDARD_SPACING*row_count,roof_thickness,270,0,0,entities_in_object)
                        else # add 8'x24' panels
                            panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,EIGHT_FOOT_PANEL,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+STANDARD_SPACING*row_count,roof_thickness,270,0,0,entities_in_object)
                        end # if
                        panels[panel_count] = panel

                        # add vertical block spline
                        
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+LONG_SPACING+BS_OFFSET,bs_y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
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
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_height,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+((column_count+1)*LONG_SPACING)+BS_OFFSET,bs_y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)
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
                                panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,fractional_panel_veritcal*12,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+(row_count*STANDARD_SPACING),roof_thickness,270,0,0,entities_in_object)
                            else
                                panel = SIP_builder.insert_roof_object(SIP_panel,"SIP",fractional_panel_horizontal*12,EIGHT_FOOT_PANEL,roof_thickness,-left_rake_overhang,-eave_overhang_hypot+(row_count*STANDARD_SPACING),roof_thickness,270,0,0,entities_in_object)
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
                        lumber = SIP_builder.insert_roof_object(SIP_bs,"Roof Spline",bs_width,BS_THICKNESS,roof_thickness-1,-left_rake_overhang+TWO_BY_THICKNESS,-eave_overhang_hypot+TWO_BY_THICKNESS+((row_count+1)*STANDARD_SPACING)-BS_THICKNESS-GAP/2,roof_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)

                        # add chases at 4' OC starting at 2'
                        center = Geom::Point3d.new(-left_rake_overhang,CHASE_V1_OFFSET+(row_count*STANDARD_SPACING)-eave_overhang_hypot,roof_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Roof Chase")

                        center = Geom::Point3d.new(-left_rake_overhang,CHASE_V2_OFFSET+(row_count*STANDARD_SPACING)-eave_overhang_hypot,roof_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:"Roof Chase")
                    else # add chases at center of panel
                        center = Geom::Point3d.new(-left_rake_overhang,panel.height/2+(row_count*STANDARD_SPACING)-eave_overhang_hypot,roof_thickness/2)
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
                        puts("Plumb angle sent: #{plumb_angle_in_radians.radians}") if DEBUG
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

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Eave End Cap",pts,roof_thickness-2*SKIN_THICKNESS,-left_rake_overhang,-eave_overhang_hypot,roof_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)
                else
                    plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness-1)
                    plumb_opposite= SIP_tools.pitch_opposite(pitch,roof_thickness-1)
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

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Beveled Eave End Cap",pts,plumb_hypot,-left_rake_overhang,-eave_overhang_hypot+plumb_opposite+bottom_plumb_offset,roof_thickness-SKIN_THICKNESS,270-plumb_angle_in_radians.radians,0,0,entities_in_object)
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

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Ridge End Cap",pts,roof_thickness-2*SKIN_THICKNESS,-left_rake_overhang,SIP_tools.distance_2pts(ridge.first,eave.first)+ridge_overhang_hypot-TWO_BY_THICKNESS,roof_thickness-SKIN_THICKNESS,270,0,0,entities_in_object)
                elsif ridge_style == PLUMB_CUT
                    plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness-1)
                    two_by_opposite = SIP_tools.pitch_opposite(pitch,TWO_BY_THICKNESS)
                    plumb_angle_in_radians = Math.acos((roof_thickness-1)/plumb_hypot)
                    panel_plumb_opposite = SIP_tools.pitch_opposite(pitch,roof_thickness)
                    two_by_hypot = SIP_tools.pitch_hypot(pitch,TWO_BY_THICKNESS)
                    skin_plumb_opposite = SIP_tools.pitch_opposite(pitch,SKIN_THICKNESS)

                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,0,0]
                    pts[2] = [SIP_tools.distance_2pts(eave.first,eave.last)+left_rake_overhang+right_rake_overhang,-two_by_opposite,TWO_BY_THICKNESS]
                    pts[3] = [0,-two_by_opposite,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Beveled Ridge End Cap",pts,plumb_hypot,-left_rake_overhang,SIP_tools.distance_2pts(ridge.first,eave.first)+ridge_overhang_hypot+panel_plumb_opposite-skin_plumb_opposite-two_by_hypot,roof_thickness-SKIN_THICKNESS,270-plumb_angle_in_radians.radians,0,0,entities_in_object) # removed  
                end # if
            end # add_ridge_end_cap!
            #------------------------------------------------------
            def add_end_cap_right!
                ridge_overhang_hypot = SIP_tools.pitch_hypot(pitch,@ridge_overhang)
                eave_overhang_hypot = SIP_tools.pitch_hypot(pitch,@eave_overhang)
                plumb_angle_in_radians = SIP_tools.pitch_plumb_angle(pitch)

                # if ridge is plumb cut
                puts("Ridge style in right end cap: #{ridge_style}") if DEBUG
                if ridge_style == PLUMB_CUT
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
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
                lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Rake End Cap",pts,roof_thickness-1,SIP_tools.distance_2pts(eave.first,eave.last)+right_rake_overhang,y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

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
                    ridge_plumb_hypot = SIP_tools.pitch_hypot(pitch,roof_thickness)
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

                lumber = SIP_builder.insert_roof_object_with_points(SIP_2x,"Rake End Cap",pts,roof_thickness-1,-left_rake_overhang+TWO_BY_THICKNESS,y_offset,roof_thickness-SKIN_THICKNESS,270,0,90,entities_in_object)

                # mitre end if needed
                lumber.mitre_2x!("top",plumb_angle_in_radians.radians) if ridge_style == PLUMB_CUT
                lumber.mitre_2x!("bottom",plumb_angle_in_radians.radians) if eave_style == PLUMB_CUT
            end # add_end_cap_left
            #------------------------------------------------------
            # Roof thickness is based on Z versus Y for other objects
            def thickness
                front_start_point = front_corners_ordered.first 
                back_start_point = back_corners_ordered.first
                if back_start_point.z - front_start_point.z < 1
                    count = 0
                    front_corners_ordered.each {|point|puts("Front Point[#{count}]: #{point}") if DEBUG
                        count += 1
                    }  if DEBUG_POINT_DETAIL
                    count = 0
                    back_corners_ordered.each {|point|puts("Back Point[#{count}]: #{point}")  if DEBUG
                        count += 1
                    }  if DEBUG_POINT_DETAIL
                    puts("#{self}:Thickness: #{back_start_point.z - front_start_point.z}") if DEBUG
                end #end if
                return_value = back_start_point.z - front_start_point.z
                
                return return_value
            end # thickness
            #------------------------------------------------------
            # Returns an array of Point3Ds on the top of the object - CHANGED
            def top
                # get Point3Ds on the front face
                points = front_corners_ordered

                # sort by y values
                points.sort_by! {|point| point.y}

                # select Point3Ds with Y values equal to highest Y value
                max_y_pt = points.last
                return_value = points.select {|point| point.y == max_y_pt.y}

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
                puts("Raw Corners:") if DEBUG_POINT_DETAIL
                new_loop.each {|point|
                    return_value[count] = point.position#.transform! trans
                    puts("#{point.position}") if DEBUG
                    count += 1
                } # each
            
                # find the Point3D with the minimum X and minimum y value, lower left corner point
                min_x = MAX_VALUE
                min_y = MAX_VALUE
                count = 0
                min_count = 0
                return_value.each {|point|
                    if ((point.x <= min_x) && (point.y <= min_y))
                        min_x = point.x
                        min_y = point.y
                        min_count = count
                    end # if
                    count += 1
                } # each

                # rotate so that Left Most is in position [0]
                return_value.rotate!(min_count)
                puts("#{type} Corners:") if DEBUG_POINT_DETAIL
                return_value.each {|point|puts("#{point}") if DEBUG}

                return return_value
            end # corners_ordered
        end # SIP_roof
    end # SIP_structures
end # TLH_Structures_LLC