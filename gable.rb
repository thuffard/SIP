# SIP_2x class used framing lumber
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_gable < SIP_object
                attr_reader :exterior_layer,:interior_layer,:rake,:pitch
                def post_initialize(**opts)
                    @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                    @interior_layer = opts[:interior_layer] || default_interior_layer
                    @definition = opts[:definition] || default_definition
                    @rake = opts[:rake]
                    @pitch = opts[:pitch]
                end # post_initialize
                #------------------------------------------------------
                def default_layer
                    "2 - Building Element - Walls"
                end # default_layer
                #------------------------------------------------------
                def default_definition
                    "Gable Wall"
                end # default_definition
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
                    face.set_attribute "attributes", "type", "exterior"
                    face.layer = SIP_tools.add_layer("1 - Walls - Exterior")
                    SIP_tools.add_materials(face,"ex_wall",true)
                    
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
                    face.set_attribute "attributes", "type", "interior"
                    face.layer = SIP_tools.add_layer("1 - Walls - Interior")
                    SIP_tools.add_materials(face,"in_wall",true)
                    
                    #add side right
                    if rake == "Right"
                        pts[0] = [width,0,0]
                        pts[1] = [width,thickness,0]
                        pts[2] = [width,thickness,height+(width*pitch/12)]
                        pts[3] = [width,0,height+(width*pitch/12)]
                        face = entities_in_object.add_face pts
                        face.set_attribute "attributes", "type", "right side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_tools.add_materials(face,"side_wall",true)
                    elsif height > 0
                        pts[0] = [width,0,0]
                        pts[1] = [width,thickness,0]
                        pts[2] = [width,thickness,height]
                        pts[3] = [width,0,height]
                        face = entities_in_object.add_face pts
                        face.set_attribute "attributes", "type", "right side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_tools.add_materials(face,"side_wall",true)
                    end # if

                    #add side left
                    if rake == "Left"
                        pts[0] = [0,0,0]
                        pts[1] = [0,thickness,0]
                        pts[2] = [0,thickness,height+(width*pitch/12)]
                        pts[3] = [0,0,height+(width*pitch/12)]
                        face = entities_in_object.add_face pts
                        face.set_attribute "attributes", "type", "left side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_tools.add_materials(face,"side_wall",true)
                    elsif height > 0.0
                        pts[0] = [0,0,0]
                        pts[1] = [0,thickness,0]
                        pts[2] = [0,thickness,height]
                        pts[3] = [0,0,height]
                        face = entities_in_object.add_face pts
                        face.set_attribute "attributes", "type", "left side"
                        face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                        SIP_tools.add_materials(face,"side_wall",true)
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
                    face.set_attribute "attributes", "type", "top"
                    face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                    SIP_tools.add_materials(face,"side_wall",true)
                    
                    #add bottom
                    pts[0] = [0,0,0]
                    pts[1] = [0,thickness,0]
                    pts[2] = [width,thickness,0]
                    pts[3] = [width,0,0]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                    SIP_tools.add_materials(face,"side_wall",true)
                end # add_faces
                #------------------------------------------------------
                def fill_with_panels!
                    #add SIP panels
                    if height < 96.0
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
                        lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-3,3,thickness-1,vSIP_spacing+1.4375,0.5,1.5,90,entities_in_object)

                    end # if
                    panel_number = 1
                    while panel_number < whole_panels
                        #add  panel
                        new_panel = SIP_builder.add_panel_next_to_current(panel,"Right",vSIP_width)
                        panel = new_panel
                        #add block splines
                        lumber = SIP_builder.insert_object(SIP_bs,"Wall Spline",height-3,3,thickness-1,((panel_number+1)*vSIP_spacing)+1.4375,0.5,1.5,90,entities_in_object)

                        panel_number +=1
                    end # while
                    if fractional_panel >= 0.25
                        panel = SIP_builder.add_panel_next_to_current(panel,"Right",fractional_panel*12)
                        #panel = SIP_builder.insert_object(SIP_panel,"SIP",fractional_panel*12,height,thickness,vSIP_spacing*whole_panels,0,0,0,entities_in_object)
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                end # fill_with_panels
                #------------------------------------------------------
                def add_bottom_plate!
                    puts("Length: #{width}")
                    componentdefinition = entities_in_object.parent
                    puts("Definition: #{componentdefinition.name}")
                    componentdefinition.invalidate_bounds

                     # lumber uses length vs width
                     length = width
                     puts("Length: #{length}")
                     puts("Height: #{height}")
 
                     rise = length*pitch/12
                     
                     tan_angle = pitch/12.0
                     radians =  Math.atan(tan_angle)
                     angle_in_degrees = radians.radians
                     puts("Angle: #{angle_in_degrees}")       
                     hypot_length = Math.hypot(length,rise)
                     shift = Math.tan(radians)*1.5
                     shift_hypot = Math.hypot(1.5,shift)
                     puts("Shift: #{shift}")
                     puts("Shift hypo: #{shift_hypot}")
 
                    lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,1.5,thickness-1,0,0.5,0,0,entities_in_object)
                end # add_bottom_plate
                #------------------------------------------------------
                def add_top_plate!
                    componentdefinition = entities_in_object.parent
                    puts("Definition: #{componentdefinition.name}")
                    componentdefinition.invalidate_bounds
                   
                    # lumber uses length vs width
                    length = width
                    puts("Length: #{length}")
                    puts("Height: #{height}")

                    rise = length*pitch/12
                    
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    puts("Angle: #{angle_in_degrees}")       
                    hypot_length = Math.hypot(length,rise)
                    shift = Math.tan(radians)*1.5
                    shift_hypot = Math.hypot(1.5,shift)
                    puts("Shift: #{shift}")
                    puts("Shift hypo: #{shift_hypot}")


                    # add top plate
                    if rake == "Left"
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [hypot_length,0,0]
                        lumber_pts[2] = [hypot_length-shift,0,1.5]
                        lumber_pts[3] = [-shift,0,1.5]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"Gable Top Plate",lumber_pts,thickness-1,0,0.5,height-shift_hypot,-angle_in_degrees,entities_in_object)
                    elsif # == "Right"
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [hypot_length,0,0]
                        lumber_pts[2] = [hypot_length+shift,0,1.5]
                        lumber_pts[3] = [+shift,0,1.5]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"Gable Top Plate",lumber_pts,thickness-1,0,0.5,height-rise-shift_hypot,angle_in_degrees,entities_in_object)
                    end # if                    
                end # add_top_plate
                #------------------------------------------------------
                def add_end_cap_right!
                    # lumber uses length vs width

                    componentdefinition = entities_in_object.parent
                    puts("Definition: #{componentdefinition.name}")
                    componentdefinition.invalidate_bounds

                    length = width
                    puts("Length: #{length}")
                    puts("Height: #{height}")
                    rise = length*pitch/12
                    
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    puts("Angle: #{angle_in_degrees}")       
                    hypot_length = Math.hypot(length,rise)
                    shift = Math.tan(radians)*1.5
                    shift_hypot = Math.hypot(1.5,shift)
                    puts("Shift: #{shift}")
                    puts("Shift hypo: #{shift_hypot}")

                    if rake == "Right"
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [height-shift_hypot-1.5,0,0]
                        lumber_pts[2] = [height-shift_hypot-shift-1.5,0,1.5]
                        lumber_pts[3] = [0,0,1.5]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-1,length,0.5,1.5,90,entities_in_object)
                    end # if
                end # add_end_cap_right
                #------------------------------------------------------
                def add_end_cap_left!
                    # lumber uses length vs width

                    componentdefinition = entities_in_object.parent
                    puts("Definition: #{componentdefinition.name}")
                    componentdefinition.invalidate_bounds

                    length = width
                    puts("Length: #{length}")
                    puts("Height: #{height}")
                    rise = length*pitch/12
                    puts("Rise: #{rise}")
                    
                    tan_angle = pitch/12.0
                    radians =  Math.atan(tan_angle)
                    angle_in_degrees = radians.radians
                    puts("Angle: #{angle_in_degrees}")     
                    hypot_length = Math.hypot(length,rise)
                    shift = Math.tan(radians)*1.5
                    shift_hypot = Math.hypot(1.5,0.75)
                    puts("Shift: #{shift}")
                    puts("Shift hypo: #{shift_hypot}")

                    if rake == "Right"
                        lumber_pts = []
                        lumber_pts[0] = [0,0,0]
                        lumber_pts[1] = [height-rise-1.5,0,0]
                        lumber_pts[2] = [height-rise-shift-1.5,0,1.5]
                        lumber_pts[3] = [0,0,1.5]
                        lumber = SIP_builder.insert_object_with_points(SIP_2x,"End Cap",lumber_pts,thickness-1,1.5,0.5,1.5,90,entities_in_object)
                    end # if
                end # add_end_cap_left!
            end # SIP_2x
        end # SIP_structures
    end # Extensions
end # Sketchup