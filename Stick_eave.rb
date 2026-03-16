module TLH_Structures_LLC
    module SIP_structures
        # Stick_eave class represent stick built eave walls
        class Stick_eave < SIP_object
            attr_reader :exterior_layer,:interior_layer,:rake,:pitch
            def post_initialize(opts) # **
                @exterior_layer = opts[:exterior_layer] || default_exterior_layer
                @interior_layer = opts[:interior_layer] || default_interior_layer
                @definition = opts[:definition] || default_definition
                @type = opts[:type] || default_type
                #@rake = opts[:rake] || default_rake
                #@pitch = opts[:pitch] || default_pitch
            end # post_initialize
            #------------------------------------------------------
            def default_layer
                "2 - Building Element - Framing"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Wall"
            end # default_definition
            #------------------------------------------------------
            def default_type
                "Division Wall"
            end # default_definition
            #------------------------------------------------------
            #def default_rake
            #    raise NotImplementedError
            #end # default_rake
            #------------------------------------------------------
            #def default_pitch
            #    raise NotImplementedError
            #end # default_pitch
            #------------------------------------------------------
            def default_exterior_layer
                @exterior_layer = "1 - Walls - Interior"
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
            def add_faces(width,height,thickness)
                #add exterior face

                pts = []
                pts[0] = [0,0,0]
                pts[1] = [width,0,0]
                pts[2] = [width,0,height]
                pts[3] = [0,0,height]

                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "exterior"
                face.layer = SIP_tools.add_layer("1 - Walls - Interior")
                SIP_painter.add_materials(face,"in_wall",true)
                
                #add interior walls
                pts[0] = [0,thickness,0]
                pts[1] = [width,thickness,0]
                pts[2] = [width,thickness,height]
                pts[3] = [0,thickness,height]

                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "interior"
                face.layer = SIP_tools.add_layer("1 - Walls - Interior")
                SIP_painter.add_materials(face,"in_wall",true)
                
                #add side right
                pts[0] = [0,0,0]
                pts[1] = [0,thickness,0]
                pts[2] = [0,thickness,height]
                pts[3] = [0,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "right side"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)

                #add side left
                pts[0] = [width,0,0]
                pts[1] = [width,thickness,0]
                pts[2] = [width,thickness,height]
                pts[3] = [width,0,height]
                face = entities_in_object.add_face pts
                face.set_attribute SIP_DICTIONARY, TYPE, "left side"
                face.layer = SIP_tools.add_layer("1 - Walls - Sides")
                SIP_painter.add_materials(face,"side_wall",true)
                
                #add top
                pts[0] = [0,0,height]
                pts[1] = [0,thickness,height]
                pts[2] = [width,thickness,height]
                pts[3] = [width,0,height]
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
            def add_bottom_plate!
                lumber = SIP_builder.insert_object(SIP_2x,"Bottom Plate",width,TWO_BY_THICKNESS,thickness,0,0,0,0,0,0,entities_in_object)
            end # add_bottom_plate
            #------------------------------------------------------
            def add_top_plates!                   
                lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,TWO_BY_THICKNESS,thickness,0,0,height-TWO_BY_THICKNESS,0,0,0,entities_in_object)
                lumber = SIP_builder.insert_object(SIP_2x,"Top Plate",width,TWO_BY_THICKNESS,thickness,0,0,height-TWO_BY_THICKNESS*2,0,0,0,entities_in_object)
            end # add_top_plate
            #------------------------------------------------------
            def fill_with_studs!
                #add studs
                stud_spacing = 16.0
                denom = (stud_spacing)/12
                number_of_studs = SIP_tools.panels_in(width/12,denom)
                puts("Studs in wall: #{number_of_studs[0] + 1}")
                whole_studs = number_of_studs[0] + 1 
                
                stud_number = 0
                if whole_studs > 0 then
                    #add studs
                    pts = []
                    pts[0] = [0,0,0]
                    pts[1] = [height - 4.5,0,0]
                    pts[2] = [height - 4.5 ,0,TWO_BY_THICKNESS]
                    pts[3] = [0,0,TWO_BY_THICKNESS]

                    lumber = SIP_builder.insert_object_with_points(SIP_2x,"Stud",pts,thickness,TWO_BY_THICKNESS,0,TWO_BY_THICKNESS,270,entities_in_object)
                    stud_number += 1
                end # if

                while stud_number < whole_studs
                    #add stud
                    lumber = SIP_builder.insert_object_with_points(SIP_2x,"Stud",pts,thickness,stud_spacing*(stud_number)+TWO_BY_THICKNESS,0,TWO_BY_THICKNESS,270,entities_in_object)
                    stud_number +=1
                end # while
                lumber = SIP_builder.insert_object_with_points(SIP_2x,"Stud",pts,thickness,width,0,TWO_BY_THICKNESS,270,entities_in_object)
            end # fill_with_studs!
            #------------------------------------------------------
        end # SIP_2x
    end # SIP_structures
end # Sketchup