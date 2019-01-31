module Sketchup
    module Extensions
        module SIP_structures
            # SIP_gable class represent gable end walls
            class SIP_gable < SIP_object
                attr_reader :exterior_layer,:interior_layer,:rake,:pitch
                def post_initialize(**opts)
                    puts("Got here: #{self}")
                    @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                    @interior_layer = opts[:interior_layer] || default_interior_layer
                    @definition = opts[:definition] || default_definition
                    @type = opts[:type] || default_type
                    @rake = opts[:rake] || default_rake
                    @pitch = opts[:pitch] || default_pitch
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
                    "Gable Wall"
                end # default_definition
                #------------------------------------------------------
                def default_rake
                    raise NotImplementedError
                end # default_rake
                #------------------------------------------------------
                def default_pitch
                    raise NotImplementedError
                end # default_pitch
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
                def rake
                    @rake
                end # rake
                #------------------------------------------------------
                def pitch
                    @pitch
                end # pitch
                #------------------------------------------------------
                def add_faces(width,height,thickness)
                    #add exterior face
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [width,0,0]
                    if rake == "Right"
                        if height == 0.0
                            pts[2] = [width,0,height+(width*pitch/12)]
                        else
                            pts[2] = [width,0,height+(width*pitch/12)]
                            pts[3] = [0,0,height]
                        end #if
                    elsif
                        if height == 0.0
                            pts[2] = [0,0,height+(width*pitch/12)]
                        else
                            pts[2] = [width,0,height]
                            pts[3] = [0,0,height+(width*pitch/12)]
                        end # if
                    end # if
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                    face.layer = SIP_tools.add_layer("1 - Walls - Exterior")
                    SIP_painter.add_materials(face,"ex_wall",true)
                    
                    #add interior walls
                    pts[0] = [0,thickness,0]
                    pts[1] = [width,thickness,0]
                    if rake == "Right"
                        if height == 0.0
                            pts[2] = [width,thickness,height+(width*pitch/12)]
                        else
                            pts[2] = [width,thickness,height+(width*pitch/12)]
                            pts[3] = [0,thickness,height]
                        end # if
                    elsif
                        if height == 0.0
                            pts[2] = [0,thickness,height+(width*pitch/12)]
                        else
                            pts[2] = [width,thickness,height]
                            pts[3] = [0,thickness,height+(width*pitch/12)]
                        end # if
                    end # if
                    face = entities_in_object.add_face pts
                    face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                    face.layer = SIP_tools.add_layer("1 - Walls - Interior")
                    SIP_painter.add_materials(face,"in_wall",true)
                    
                    #add side right
                    if rake == "Right"
                        pts[0] = [width,0,0]
                        pts[1] = [width,thickness,0]
                        pts[2] = [width,thickness,height+(width*pitch/12)]
                        pts[3] = [width,0,height+(width*pitch/12)]
                        face = entities_in_object.add_face pts
                        face.set_attribute SIP_DICTIONARY, TYPE, "right side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_painter.add_materials(face,"side_wall",true)
                    elsif height > 0
                        pts[0] = [width,0,0]
                        pts[1] = [width,thickness,0]
                        pts[2] = [width,thickness,height]
                        pts[3] = [width,0,height]
                        face = entities_in_object.add_face pts
                        face.set_attribute SIP_DICTIONARY, TYPE, "right side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_painter.add_materials(face,"side_wall",true)
                    end # if

                    #add side left
                    if rake == "Left"
                        pts[0] = [0,0,0]
                        pts[1] = [0,thickness,0]
                        pts[2] = [0,thickness,height+(width*pitch/12)]
                        pts[3] = [0,0,height+(width*pitch/12)]
                        face = entities_in_object.add_face pts
                        face.set_attribute SIP_DICTIONARY, TYPE, "left side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_painter.add_materials(face,"side_wall",true)
                    elsif height > 0.0
                        pts[0] = [0,0,0]
                        pts[1] = [0,thickness,0]
                        pts[2] = [0,thickness,height]
                        pts[3] = [0,0,height]
                        face = entities_in_object.add_face pts
                        face.set_attribute SIP_DICTIONARY, TYPE, "left side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_painter.add_materials(face,"side_wall",true)
                    end # if
                    
                    #add top
                    if rake == "Right"
                        pts[0] = [0,0,height]
                        pts[1] = [0,thickness,height]
                        pts[2] = [width,thickness,height+(width*pitch/12)]
                        pts[3] = [width,0,height+(width*pitch/12)]
                    elsif 
                        pts[0] = [0,0,height+(width*pitch/12)]
                        pts[1] = [0,thickness,height+(width*pitch/12)]
                        pts[2] = [width,thickness,height]
                        pts[3] = [width,0,height]
                    end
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
                def fill_with_panels!
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    shift_opposite= Math.tan(radians)*1.5
                    shift_hypot = Math.hypot(1.5,shift_opposite)

                    #add SIP panels
                    if height < 96.0
                        vSIP_width = 288.0
                        vSIP_spacing = 288.125
                    elsif
                        vSIP_width = 96.0
                        vSIP_spacing = 96.125
                    end # if
                    rise_ratio = pitch/12
                    denom = (vSIP_spacing)/12
                    number_of_panels = SIP_tools.panels_in(width/12,denom)
                    whole_panels = number_of_panels[0]
                    fractional_panel = number_of_panels[1]
                    if fractional_panel < 0.25
                        fractional_panel = 0
                    end # if
                   
                    if whole_panels > 0 then
                        #add panel
                        if rake == "Right"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,lower_shoulder_height]
                            pts[2] = [vSIP_width,0,lower_shoulder_height+vSIP_width*rise_ratio]
                            pts[3] = [vSIP_width,0,0]
                        elsif rake == "Left"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,upper_shoulder_height]
                            pts[2] = [vSIP_width,0,upper_shoulder_height-vSIP_width*rise_ratio]
                            pts[3] = [vSIP_width,0,0]
                        end # if 
                        panel = SIP_builder.insert_object_with_points(SIP_panel,"SIP",pts,thickness,0,0,0,0,entities_in_object)


                        #add block splines
                        if rake == "Right"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [lower_shoulder_height+(vSIP_spacing+1.4375)*rise_ratio-1.5-shift_hypot,0,0]
                            pts[2] = [lower_shoulder_height+(vSIP_spacing-1.5625)*rise_ratio-1.5-shift_hypot,0,3]
                            pts[3] = [0,0,3]

                            # add vertical echases @ 4' OC starting a 2' from edge
                            center = Geom::Point3d.new(24,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(lower_shoulder_height+24*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                            center = Geom::Point3d.new(72,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(lower_shoulder_height+72*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        elsif rake == "Left"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [upper_shoulder_height-(vSIP_spacing+1.4375)*rise_ratio-1.5-shift_hypot,0,0]
                            pts[2] = [upper_shoulder_height-(vSIP_spacing-1.5625)*rise_ratio-1.5-shift_hypot,0,3]
                            pts[3] = [0,0,3]

                            # add vertical echases @ 4' OC starting a 2' from edge
                            center = Geom::Point3d.new(CHASE_V1_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(upper_shoulder_height-CHASE_V1_OFFSET*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                            center = Geom::Point3d.new(CHASE_V2_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(upper_shoulder_height-CHASE_V2_OFFSET*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        end # if 
                        lumber = SIP_builder.insert_object_with_points(SIP_bs,"Wall Spline",pts,thickness-1,vSIP_spacing+1.4375,0.5,1.5,270,entities_in_object)
                    end # if

                    panel_number = 1
                    while panel_number < whole_panels
                        #add  panel
                        if rake == "Right"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,lower_shoulder_height+vSIP_spacing*panel_number*rise_ratio]
                            pts[2] = [vSIP_width,0,lower_shoulder_height+vSIP_spacing*(panel_number+1)*rise_ratio]
                            pts[3] = [vSIP_width,0,0]

                            # add vertical echases @ 4' OC starting a 2' from edge
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+CHASE_V1_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(lower_shoulder_height+(panel_number*STANDARD_SPACING+CHASE_V1_OFFSET)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+CHASE_V2_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(lower_shoulder_height+(panel_number*STANDARD_SPACING+CHASE_V2_OFFSET)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        elsif rake == "Left"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,upper_shoulder_height-vSIP_spacing*panel_number*rise_ratio]
                            pts[2] = [vSIP_width,0,upper_shoulder_height-vSIP_spacing*(panel_number+1)*rise_ratio]
                            pts[3] = [vSIP_width,0,0]

                            # add vertical echases @ 4' OC starting a 2' from edge
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+CHASE_V1_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(upper_shoulder_height-(panel_number*STANDARD_SPACING+CHASE_V1_OFFSET)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+CHASE_V2_OFFSET,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(upper_shoulder_height-(panel_number*STANDARD_SPACING+CHASE_V2_OFFSET)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        end # if 
                        panel = SIP_builder.insert_object_with_points(SIP_panel,"SIP",pts,thickness,vSIP_spacing*panel_number,0,0,0,entities_in_object)

                        #add block splines
                        if rake == "Right"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [lower_shoulder_height+(vSIP_spacing*(panel_number+1)+BS_OFFSET)*rise_ratio-TWO_BY_THICKNESS-shift_hypot,0,0]
                            pts[2] = [lower_shoulder_height+(vSIP_spacing*(panel_number+1)-(BS_OFFSET+GAP))*rise_ratio-TWO_BY_THICKNESS-shift_hypot,0,2*TWO_BY_THICKNESS]
                            pts[3] = [0,0,2*TWO_BY_THICKNESS]
                        elsif rake == "Left"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [upper_shoulder_height-(vSIP_spacing*(panel_number+1)+1.4375)*rise_ratio-1.5-shift_hypot,0,0]
                            pts[2] = [upper_shoulder_height-(vSIP_spacing*(panel_number+1)-1.5625)*rise_ratio-1.5-shift_hypot,0,3]
                            pts[3] = [0,0,3]
                        end # if 
                        lumber = SIP_builder.insert_object_with_points(SIP_bs,"Wall Spline",pts,thickness-2*SKIN_THICKNESS,vSIP_spacing*(panel_number+1)+BS_OFFSET,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)

                        panel_number +=1
                    end # while
                
                    if fractional_panel >= 0.25
                        if rake == "Right"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,lower_shoulder_height+vSIP_spacing*whole_panels*rise_ratio]
                            pts[2] = [fractional_panel*12,0,lower_shoulder_height+(vSIP_spacing*(whole_panels)+fractional_panel*12)*rise_ratio]
                            pts[3] = [fractional_panel*12,0,0]

                            # add vertical echases @ center of fractional panel
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+fractional_panel*12/2,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(lower_shoulder_height+(panel_number*STANDARD_SPACING+fractional_panel*12/2)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        elsif rake = "Left"
                            pts = []
                            pts[0] = [0,0,0]
                            pts[1] = [0,0,upper_shoulder_height-vSIP_spacing*whole_panels*rise_ratio]
                            pts[2] = [fractional_panel*12,0,upper_shoulder_height-(vSIP_spacing*(whole_panels)+fractional_panel*12)*rise_ratio]
                            pts[3] = [fractional_panel*12,0,0]

                            # add vertical echases @ center of fractional panel
                            center = Geom::Point3d.new(panel_number*STANDARD_SPACING+fractional_panel*12/2,thickness/2,0)
                            chase = SIP_echase.new(center:center,family:entities_in_object,length:-(upper_shoulder_height-(panel_number*STANDARD_SPACING+fractional_panel*12/2)*rise_ratio),orientation:VERTICAL,type:"Vertical Chase")
                        end # if 
                        panel = SIP_builder.insert_object_with_points(SIP_panel,"SIP",pts,thickness,vSIP_spacing*whole_panels,0,0,0,entities_in_object)

                        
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
                    lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,TWO_BY_THICKNESS,thickness-2*SKIN_THICKNESS,0,SKIN_THICKNESS,0,0,entities_in_object)
                end # add_bottom_plate
                #------------------------------------------------------
                def add_top_plate!                   
                    # lumber uses length vs width
                    length = width
 
                    rise = length*pitch/12
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    puts("Top Plate Angle: #{angle_in_degrees}")       
                    hypot_length = Math.hypot(length,rise)
                    shift_opposite= Math.tan(radians)*TWO_BY_THICKNESS
                    shift_hypot = Math.hypot(TWO_BY_THICKNESS,shift_opposite)
                    # add top plate
                    if rake == "Left" # upper shoulder on left | lower shoulder on right | insert at upper shoulder | rotate down
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [hypot_length,0,0]
                        lumber_pts[2] = [hypot_length-shift_opposite,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [-shift_opposite,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"Gable Top Plate",lumber_pts,thickness-2*SKIN_THICKNESS,0,SKIN_THICKNESS,upper_shoulder_height-shift_hypot,angle_in_degrees,entities_in_object)
                    elsif # == "Right" - lower shoulder on left | upper shoulder on right | insert at lower shoulder | rotate up
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [hypot_length,0,0]
                        lumber_pts[2] = [hypot_length+shift_opposite,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [+shift_opposite,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"Gable Top Plate",lumber_pts,thickness-2*SKIN_THICKNESS,0,SKIN_THICKNESS,lower_shoulder_height-shift_hypot,360-angle_in_degrees,entities_in_object)
                    end # if                    
                end # add_top_plate
                #------------------------------------------------------
                def add_end_cap_right!
                    # lumber uses length vs width
                    length = width

                    rise = length*pitch/12
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    hypot_length = Math.hypot(length,rise)
                    shift_opposite= Math.tan(radians)*TWO_BY_THICKNESS
                    shift_hypot = Math.hypot(TWO_BY_THICKNESS,shift_opposite)

                    if (rake == "Right") # upper shoulder
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [upper_shoulder_height-shift_hypot-TWO_BY_THICKNESS,0,0]
                        lumber_pts[2] = [upper_shoulder_height-shift_hypot-shift_opposite-TWO_BY_THICKNESS,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [0,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-2*SKIN_THICKNESS,length,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
                    elsif (rake == "Left") # lower shoulder
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [lower_shoulder_height-shift_hypot+shift_opposite-TWO_BY_THICKNESS,0,0]
                        lumber_pts[2] = [lower_shoulder_height-shift_hypot-TWO_BY_THICKNESS,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [0,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-2*SKIN_THICKNESS,length,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
                    end # if
                end # add_end_cap_right
                #------------------------------------------------------
                def add_end_cap_left!
                    # lumber uses length vs width

                    length = width
                    rise = length*pitch/12
                    
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    hypot_length = Math.hypot(length,rise)
                    shift_opposite= Math.tan(radians)*TWO_BY_THICKNESS
                    shift_hypot = Math.hypot(TWO_BY_THICKNESS,shift_opposite)
                    if (rake == "Right") # lower shoulder
                        puts("Rake: RIGHT lower shoulder")
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [lower_shoulder_height-shift_hypot+shift_opposite-TWO_BY_THICKNESS,0,0]
                        lumber_pts[2] = [lower_shoulder_height-shift_hypot-TWO_BY_THICKNESS,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [0,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-2*SKIN_THICKNESS,TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
                    elsif (rake == "Left") # upper shoulder
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [upper_shoulder_height-shift_hypot-TWO_BY_THICKNESS,0,0]
                        lumber_pts[2] = [upper_shoulder_height-shift_hypot-shift_hypot-TWO_BY_THICKNESS,0,TWO_BY_THICKNESS]
                        lumber_pts[3] = [0,0,TWO_BY_THICKNESS]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-2*SKIN_THICKNESS,TWO_BY_THICKNESS,SKIN_THICKNESS,TWO_BY_THICKNESS,270,entities_in_object)
                    end # if
                end # add_end_cap_left!
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup