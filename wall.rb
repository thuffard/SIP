# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_wall < SIP_object
                attr_reader :exterior_layer, :interior_layer
                def post_initialize(**opts)
                    @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                    @interior_layer = opts[:interior_layer] || default_interior_layer
                    @definition = opts[:definition] || default_definition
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
                def add_wall_faces(width,height,thickness)
                    #defaul insertion point
                    x = 0
                    y = 0
                    z = 0
                    
                    #add exterior face
                    pts = []
                    pts[0] = [x,y,z]
                    pts[1] = [x+width,y,z]
                    pts[2] = [x+width,y,z+height]
                    pts[3] = [x,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "exterior"
                    face.layer = SIP_utils.add_layer("1 - Walls - Exterior")
                    SIP_utils.add_materials(face,"ex_wall",true)
                        
                    #add interior face
                    pts[0] = [x,y-thickness,z]
                    pts[1] = [x+width,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x,y-thickness,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "interior"
                    face.layer = SIP_utils.add_layer("1 - Walls - Interior")
                    SIP_utils.add_materials(face,"in_wall",true)
                    
                    #add side right
                    pts[0] = [x+width,y,z]
                    pts[1] = [x+width,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x+width,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "left side"
                    face.layer = SIP_utils.add_layer("1 - Walls - Sides")
                    SIP_utils.add_materials(face,"side_wall",true)
                    
                    #add side left
                    pts[0] = [x,y,z]
                    pts[1] = [x,y-thickness,z]
                    pts[2] = [x,y-thickness,z+height]
                    pts[3] = [x,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "right side"
                    face.layer = SIP_utils.add_layer("1 - Walls - Sides")
                    SIP_utils.add_materials(face,"side_wall",true)
                    
                    #add side top
                    pts[0] = [x,y,z+height]
                    pts[1] = [x,y-thickness,z+height]
                    pts[2] = [x+width,y-thickness,z+height]
                    pts[3] = [x+width,y,z+height]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "top"
                    face.layer = SIP_utils.add_layer("1 - Walls - Sides")
                    SIP_utils.add_materials(face,"side_wall",true)
                    
                    #add side bottom
                    pts[0] = [x,y,z]
                    pts[1] = [x,y-thickness,z]
                    pts[2] = [x+width,y-thickness,z]
                    pts[3] = [x+width,y,z]
                    face = entities_in_object.add_face pts
                    face.set_attribute "attributes", "type", "bottom"
                    face.layer = SIP_utils.add_layer("1 - Walls - Sides")
                    SIP_utils.add_materials(face,"side_wall",true)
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
                    #insertion point
                    x = 0
                    y = -thickness
                    z = 0

                    #add SIP panels
                    if height < 96.0
                        vSIP_width = 288.0
                        vSIP_spacing = 288.125
                    elsif
                        vSIP_width = 96.0
                        vSIP_spacing = 96.125
                    end # if
                    denom = (vSIP_spacing)/12
                    number_of_panels = SIP_utils.panels_in(width/12,denom)
                    whole_panels = number_of_panels[0]
                    fractional_panel = number_of_panels[1]
                    if fractional_panel < 0.25
                        fractional_panel = 0
                    end # if
 
                    panel = SIP_panel.new(parent: entities_in_object, type:"SIP",layer:"5 - Panels - Walls")
                    panel.add_panel_faces(vSIP_width,height,thickness)

                    panel_number = 1

                    #add block splines
                    lumber = SIP_bs.new(parent: entities_in_object, type:"Wall Spline",layer:"5 - PanFraming")
                    lumber.add_BS_faces(height-3,3,thickness-1,x+((panel_number*vSIP_spacing)+1.4375),y+0.5,z+1.5)
                    rotate_pt = [x+((panel_number*vSIP_spacing)+1.4375),y+0.5,z+1.5]
                    lumber.rotate!(0,1,0,-90.degrees,rotate_pt)

                    while panel_number < whole_panels
                        next_panel = SIP_panel.new(parent: entities_in_object, type:"SIP",layer:"5 - Panels - Walls")
                        next_panel.object=(panel.object.copy)
                        move_by = [vSIP_spacing*panel_number,0,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        next_panel.object.move! move_transformation
                        status = next_panel.object.make_unique
                        next_panel.object.name = next_panel.type
                        next_panel.object.layer = SIP_utils.add_layer(next_panel.default_layer)

                        #add block splines
                        lumber = SIP_bs.new(parent: entities_in_object, type:"Wall Spline",layer:"5 - PanFraming")
                        lumber.add_BS_faces(height-3,3,thickness-1,x+(((panel_number+1)*vSIP_spacing)+1.4375),y+0.5,z+1.5)
                        rotate_pt = [x+(((panel_number+1)*vSIP_spacing)+1.4375),y+0.5,z+1.5]
                        lumber.rotate!(0,1,0,-90.degrees,rotate_pt)

                        #lumber.new_bs(wall.height-3,3,wall.thickness-1,x+(((panel_number+1)*vSIP_spacing)-1.4375),y+0.5,z+1.5)

                        panel_number +=1
                    end # while
                    if fractional_panel >= 0.25
                        panel = SIP_panel.new(parent: entities_in_object, type:"SIP",layer:"5 - Panels - Walls")
                        panel.add_panel_faces(fractional_panel*12,height,thickness)
                        move_by = [vSIP_spacing*whole_panels,0,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        panel.object.move! move_transformation
                    elsif # ERROR MESSAGE
                        UI.messagebox("ERROR MESSAGE: A panel smaller than 4'' was needed.  It was not added.  Please take note and address manually.")
                    end #if
                end # fill_with_panels
                #------------------------------------------------------
                def add_bottom_plate!
                    lumber = SIP_2x.new(parent: entities_in_object, type:"Bottom Plate",layer:"5 - PanFraming")
                    lumber.add_2x_faces(width,1.5,-(thickness-1.0),0,-0.5,0)
                end # add_bottom_plate
                #------------------------------------------------------
                def add_top_plate!
                    lumber = SIP_2x.new(parent: entities_in_object, type:"Top Plate",layer:"5 - PanFraming")
                    lumber.add_2x_faces(width,1.5,-(thickness-1.0),0,-0.5,height)
                end # add_top_plate
                #------------------------------------------------------
                def add_end_cap_right!
                    lumber = SIP_2x.new(parent: entities_in_object, type:"End Cap",layer:"5 - PanFraming")
                    lumber.add_2x_faces(height-3,1.5,-(thickness-1.0),0,-0.5,1.5)
                    rotate_pt = [0,-0.5,1.5]
                    lumber.rotate!(0,1,0,-90.degrees,rotate_pt)
                end # add_end_cap_right
                #------------------------------------------------------
                def add_end_cap_left!
                    lumber = SIP_2x.new(parent: entities_in_object, type:"End Cap",layer:"5 - PanFraming")
                    lumber.add_2x_faces(height-3,1.5,-(thickness-1.0),width-1.5,-0.5,1.5)
                    rotate_pt = [width-1.5,-0.5,1.5]
                    lumber.rotate!(0,1,0,-90.degrees,rotate_pt)
                end # add_end_cap_left
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup