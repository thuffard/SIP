module TLH_Structures_LLC
    module SIP_structures
        # SIP_floor class represents the floors in the model
        class SIP_floor < SIP_object
            attr_reader :exterior_layer,:interior_layer,:corners,:floor_thickness
            def post_initialize(opts) # **
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
                @corners = opts[:corners] || default_corners 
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
                "2 - Building Element - Floors"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Floor"
            end # default_definition
            #------------------------------------------------------
            def default_type
                "Floor"
            end # default_definition
            #------------------------------------------------------
            def corners
                @corners
            end # corners
            #------------------------------------------------------
            def default_corners
                faces = entities_in_object.select {|entity| entity.is_a?(Sketchup::Face)}
                faces = faces.select {|face| face.get_attribute(SIP_DICTIONARY,INTERIOR_FACE)}
                if (faces.count == 0) || (faces.count > 1)
                    raise NotImplementedError
                else 
                    floor = faces.first
                    corner_points = floor.outer_loop.vertices
                    corner_points = SIP_tools.array_of_vertexes_to_array_of_array_points(corner_points)
                    corner_points = SIP_tools.sort_by_index(corner_points,false,0,1)
                    corner_points = SIP_tools.array_of_array_points_to_array_of_point(corner_points)
                    point = corner_points[2]
                    corner_points[2] = corner_points[3]
                    corner_points[3] = point

                    return corner_points
                end # if 
            end # default_corners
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
                @exterior_layer = "1 - Floors"
            end # default_exterior_layer
            #------------------------------------------------------
            def default_interior_layer
                @interior_layer = "1 - Floors"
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
                corner_points = corners
                puts("Width: #{width}")
                height = corner_points[0].distance(corner_points[1])
                puts("Height: #{height}")

                if corner_points.count == 4
                    # add floor top
                    floor_top_pts = []

                    floor_top_pts[0] = [0,0,0]
                    floor_top_pts[1] = [0,height,0]
                    floor_top_pts[2] = [width,height,0]
                    floor_top_pts[3] = [width,0,0]
                    
                    face = entities_in_object.add_face floor_top_pts
                    face.set_attribute SIP_DICTIONARY, TYPE, INTERIOR_FACE
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"in_floor",true)

                    # add floor bottom
                    floor_bottom_pts = []

                    floor_bottom_pts[0] = [0,0,-floor_thickness]
                    floor_bottom_pts[1] = [0,height,-floor_thickness]
                    floor_bottom_pts[2] = [width,height,-floor_thickness]
                    floor_bottom_pts[3] = [width,0,-floor_thickness]

                    face = entities_in_object.add_face floor_bottom_pts
                    face.set_attribute SIP_DICTIONARY, TYPE, EXTERIOR_FACE
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"ex_floor",true)


                    # add side 1
                    pts = []
                    pts[0] = floor_top_pts[0]
                    pts[1] = floor_top_pts[1]
                    pts[2] = floor_bottom_pts[1]
                    pts[3] = floor_bottom_pts[0]
                    puts("Points: #{pts}")
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"side_floor",true)
                    
                    # add side 2
                    pts[0] = floor_top_pts[0]
                    pts[1] = floor_top_pts[3]
                    pts[2] = floor_bottom_pts[3]
                    pts[3] = floor_bottom_pts[0]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"side_floor",true)

                    # add side 3
                    pts[0] = floor_top_pts[1]
                    pts[1] = floor_top_pts[2]
                    pts[2] = floor_bottom_pts[2]
                    pts[3] = floor_bottom_pts[1]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"side_floor",true)

                    # add side 4
                    pts[0] = floor_top_pts[2]
                    pts[1] = floor_top_pts[3]
                    pts[2] = floor_bottom_pts[3]
                    pts[3] = floor_bottom_pts[2]
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "side"
                    face.layer = SIP_tools.add_layer("1 - Floors")
                    SIP_painter.add_materials(face,"side_floor",true)
                end # if
            end # add_faces
            #------------------------------------------------------
            def fill_with_panels_vertical!
                bs_height = height-4*TWO_BY_THICKNESS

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
                if fractional_panel_veritcal < 0.25
                    fractional_panel_veritcal = 0.0
                end # if
                
                # add SIP panels
                # keep an array of added panels
                row_count = 0
                column_count = 0
                panel_count = 0
                while row_count <= whole_panels_veritcal
                    column_count = 0
                    puts("Row count: #{row_count} of #{whole_panels_veritcal} | #{fractional_panel_veritcal} rows") if DEBUG
                    puts("Column count: #{column_count} of #{whole_panels_horizontal} | #{fractional_panel_horizontal} columns") if DEBUG
                    if whole_panels_horizontal > 0
                        # add panel
                        if row_count == whole_panels_veritcal
                            panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",EIGHT_FOOT_PANEL,fractional_panel_veritcal*12,floor_thickness,0,+LONG_SPACING*row_count,0,270,0,0,entities_in_object)
                        else
                            panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",EIGHT_FOOT_PANEL,TWENTY_FOUR_FOOT_PANEL,floor_thickness,0,+LONG_SPACING*row_count,0,270,0,0,entities_in_object)
                        end # if

                        # add echases @ 4' OC starting at 2' offset of the panel
                        center = Geom::Point3d.new(CHASE_V1_OFFSET,0,-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height,orientation:CHASE_IN_FLOOR,type:"Floor Chase")
                        center = Geom::Point3d.new(CHASE_V2_OFFSET,0,-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height,orientation:CHASE_IN_FLOOR,type:"Floor Chase")
    
                        if row_count == 0
                            # add block splines
                            lumber = SIP_builder.insert_floor_object(SIP_bs,"Floor Spline",bs_height,BS_THICKNESS,floor_thickness-1,+STANDARD_SPACING+BS_OFFSET,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
                        end # if
                        panel_count += 1
                        column_count += 1
                    end # if
                    while column_count < whole_panels_horizontal
                        # add  panel
                        panel = SIP_builder.add_floor_panel_next_to_current(panel,COPY_TO_RIGHT,EIGHT_FOOT_PANEL)

                        # add echases @ 4' OC starting at 2' offset of the panel
                        center = Geom::Point3d.new(CHASE_V1_OFFSET+((column_count)*STANDARD_SPACING),0,-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height,orientation:CHASE_IN_FLOOR,type:"Floor Chase")
                        center = Geom::Point3d.new(CHASE_V2_OFFSET+((column_count)*STANDARD_SPACING),0,-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height,orientation:CHASE_IN_FLOOR,type:"Floor Chase")

                        if row_count == 0
                        # add block splines if first pass through
                            lumber = SIP_builder.insert_floor_object(SIP_bs,"Floor Spline",bs_height,BS_THICKNESS,floor_thickness-1,((panel_count+1)*STANDARD_SPACING)+BS_OFFSET,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
                        end # if
                        
                        panel_count += 1
                        column_count += 1
                    end # while
                    if fractional_panel_horizontal >= 0.25
                        # add fractional panel
                        if whole_panels_horizontal > 0 # add a fractional panel to the right (same height).  Multiple columns
                            panel = SIP_builder.add_floor_panel_next_to_current(panel,COPY_TO_RIGHT,fractional_panel_horizontal*12)
                        elsif whole_panels_horizontal == 0 # only one column wide so add a factional panel
                            puts("@@Height:#{height}")
                            panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",fractional_panel_horizontal*12,height,floor_thickness,0,0,0,270,0,0,entities_in_object)
                        end # if

                        # add echase in center of fractional panel
                        center = Geom::Point3d.new(panel.width/2+((column_count)*STANDARD_SPACING),0,-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:height,orientation:CHASE_IN_FLOOR,type:"Floor Chase")

                        panel_count += 1
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                    row_count += 1
                end # while
            end # fill_with_panels_vertical!
            #------------------------------------------------------
            def fill_with_panels_horizontal!
                bs_height = height - 4*TWO_BY_THICKNESS
                bs_width = width - 4*TWO_BY_THICKNESS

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
                row_count = 0
                column_count = 0
                panel_count = 0
                while ((row_count <= whole_panels_veritcal) && (fractional_panel_veritcal > 0)) || ((row_count < whole_panels_veritcal) && (fractional_panel_veritcal == 0))
                    column_count = 0
                    puts("Row count: #{row_count} of #{whole_panels_veritcal} | #{fractional_panel_veritcal} rows") if DEBUG
                    puts("Column count: #{column_count} of #{whole_panels_horizontal} | #{fractional_panel_horizontal} columns") if DEBUG
                    if whole_panels_horizontal > 0
                        #add panel
                        puts("Column Count First: #{column_count}")
                        if row_count == whole_panels_veritcal # add fractional height x 24'
                            panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,fractional_panel_veritcal*12,floor_thickness,0,+STANDARD_SPACING*row_count,0,270,0,0,entities_in_object)
                        else # add 8'x24' panels
                            panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",TWENTY_FOUR_FOOT_PANEL,EIGHT_FOOT_PANEL,floor_thickness,0,STANDARD_SPACING*row_count,0,270,0,0,entities_in_object)
                        end # if

                        # add vertical block spline
                        
                        lumber = SIP_builder.insert_floor_object(SIP_bs,"Floor Spline",bs_height,BS_THICKNESS,floor_thickness-1,LONG_SPACING+BS_OFFSET,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
             
                        panel_count += 1
                        column_count += 1
                    end # if
                    while column_count < whole_panels_horizontal
                        puts("Column Count Middle: #{column_count}")
                        #add  panel
                        panel = SIP_builder.add_floor_panel_next_to_current(panel,COPY_TO_RIGHT,TWENTY_FOUR_FOOT_PANEL)

                        # add vertical block spline
                        lumber = SIP_builder.insert_floor_object(SIP_bs,"Floor Spline",bs_height,BS_THICKNESS,floor_thickness-1,((column_count+1)*LONG_SPACING)+BS_OFFSET,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)

                        panel_count += 1
                        column_count += 1
                    end # while

                    if fractional_panel_horizontal >= 0.25
                        puts("Column Count Last: #{column_count}")
                        if whole_panels_horizontal > 0 # if more than 1 column wide
                            panel = SIP_builder.add_floor_panel_next_to_current(panel,COPY_TO_RIGHT,fractional_panel_horizontal*12)

                        elsif whole_panels_horizontal == 0 # only one column wide
                            if whole_panels_veritcal == row_count # if panel is a fractional height
                                panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",fractional_panel_horizontal*12,fractional_panel_veritcal*12,floor_thickness,0,(row_count*STANDARD_SPACING),0,270,0,0,entities_in_object)
                            else
                                panel = SIP_builder.insert_floor_object(SIP_panel,"SIP",fractional_panel_horizontal*12,EIGHT_FOOT_PANEL,floor_thickness,0,(row_count*STANDARD_SPACING),0,270,0,0,entities_in_object)
                            end # if
                        end # if
                        panel_count += 1
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                    # add horizontal block spline and horizontal echases
                    if (row_count < whole_panels_veritcal) && (whole_panels_veritcal > 0)
                        # add block spline
                        lumber = SIP_builder.insert_floor_object(SIP_bs,"Floor Spline",bs_width,BS_THICKNESS,floor_thickness-2*SKIN_THICKNESS,2*TWO_BY_THICKNESS,TWO_BY_THICKNESS+((row_count+1)*STANDARD_SPACING)-BS_THICKNESS-GAP/2,-SKIN_THICKNESS,270,0,0,entities_in_object)

                        # add chases at 4' OC starting at 2'
                        center = Geom::Point3d.new(0,CHASE_V1_OFFSET+(row_count*STANDARD_SPACING),-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:CHASE_IN_FLOOR)

                        center = Geom::Point3d.new(0,CHASE_V2_OFFSET+(row_count*STANDARD_SPACING),-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:CHASE_IN_FLOOR)
                    else # add chases at center of panel
                        center = Geom::Point3d.new(0,panel.height/2+(row_count*STANDARD_SPACING),-floor_thickness/2)
                        chase = SIP_echase.new(center:center,family:entities_in_object,length:width,orientation:HORIZONTAL,type:CHASE_IN_FLOOR)
                    end # if
                    row_count += 1
                end # while 
            end # fill_with_panels_horizontal!
            #------------------------------------------------------
            def add_bottom_double_end_caps!
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",width,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,0,0,-SKIN_THICKNESS,270,0,0,entities_in_object)
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",width,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,0,TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,0,entities_in_object)
            end # add_bottom_double_end_caps!
            #------------------------------------------------------
            def add_top_double_end_caps!
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",width,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,0,height-2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,0,entities_in_object)
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",width,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,0,height-TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,0,entities_in_object)
            end # add_top_double_end_caps!
            #------------------------------------------------------
            def add_left_double_end_caps!
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",height-4*TWO_BY_THICKNESS,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,TWO_BY_THICKNESS,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",height-4*TWO_BY_THICKNESS,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,2*TWO_BY_THICKNESS,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
            end # add_left_double_end_caps!
            #------------------------------------------------------
            def add_right_double_end_caps!
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",height-4*TWO_BY_THICKNESS,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,width,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
                lumber = SIP_builder.insert_floor_object(SIP_2x,"Double End Cap",height-4*TWO_BY_THICKNESS,TWO_BY_THICKNESS,floor_thickness-2*SKIN_THICKNESS,width-TWO_BY_THICKNESS,2*TWO_BY_THICKNESS,-SKIN_THICKNESS,270,0,90,entities_in_object)
            end # add_right_double_end_caps!
            #------------------------------------------------------
            # Returns an array of Point3Ds on the top of the object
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
            # Returns an array of Point3Ds on the bottom of the object 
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
            # Returns an array of Point3Ds on the right of the object 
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
            # Returns an array of Point3Ds on the left of the object 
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
            # of the left and right sides 
            def width
                return_value = corners[0].distance(corners[3])
                
                return return_value
            end # width
            #------------------------------------------------------
            # returns the maximum length between the top and the bottom points
            # of the left and right sides 
            def height                 
                return_value = corners[0].distance(corners[1])

                return return_value
            end # height
            #------------------------------------------------------
            # Returns an array of Point3D ordered from lower left clockwise
            # <type> is a dictionary entry describing the face to target
            # returns an array of Point3ds for the <type> face 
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