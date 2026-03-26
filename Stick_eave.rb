module TLH_Structures_LLC
    module SIP_structures
        # Stick_eave class represent stick built eave walls
        class Stick_eave < SIP_object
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
            end # default_type
            #------------------------------------------------------
            # Both faces use interior layer/material (interior division wall)
            def default_exterior_layer
                "1 - Walls - Interior"
            end # default_exterior_layer
            #------------------------------------------------------
            def add_faces(width, height, thickness)
                draw_rectangular_faces(width, height, thickness,
                    "1 - Walls - Interior", "in_wall",
                    "1 - Walls - Interior", "in_wall")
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
        end # Stick_eave
    end # SIP_structures
end # TLH_Structures_LLC
