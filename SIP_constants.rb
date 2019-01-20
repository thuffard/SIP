# Constants used in the SIP_structures module
module Sketchup
    module Extensions
        module SIP_structures
            #------------------------------------------------------
            # Dictiontary constants
            SIP_DICTIONARY = "SIP_attributes"
            MODEL_SET = "model set"
            TYPE = "type"
            DEFINITION = "definition"
            FIRST_FLR_ELEV = "first floor elevation"
            SECOND_FLR_ELEV = "second floor elevation"
            THIRD_FLR_ELEV = "third floor elevation"
            BASEMENT_ELEV = "basement elevation"
            WALL_THICKNESS = "wall thickness"
            ROOF_THICKNESS = "roof thickness"
            ROOF_PITCH = "roof pitch"
            STANDARD_BEAM_DEPTH = "standard beam depth"
            EAVE_OVERHANG = "eave overhang"
            LEFT_RAKE_OVERHANG = "left rake overhang"
            RIGHT_RAKE_OVERHANG = "right rake overhang"

            INTERIOR_FACE = "interior"
            EXTERIOR_FACE = "exterior"

            AVAILABLE_BEAM_DEPTHS = [11.875,14,15,16,18,21,22.5,24]#"11 7/8''|14''|15''|16''|18''|21''|22 1/2''|24''"
            AVAILABLE_BEAM_THICKNESSES = [3.5,5.5]#"3 1/2''|5 1/2''"
            AVAILABLE_WALL_THICKNESSES = [4.5,6.5,8.25]#"4 1/2''|6 1/2''|8 1/4''"
            AVAILABLE_ROOF_THICKNESSES = [6.5,8.25,10.25,12.25]#"6 1/2''|8 1/4''|10 1/4''|12 1/4''"

            #------------------------------------------------------
            # Designer constants
            VERTICAL = "Vertical"
            HORIZONTAL = "Horizontal"
            #------------------------------------------------------
            # Window & Door constants
            DOOR_WINDOW_SIDE_NAMES = ["left jamb","header","right jamb","sill","interior","exterior"]

            #------------------------------------------------------
            # Lumber constants
            START = 0
            FINISH = 1
            LUMBER_SIDE_NAMES = ["left side","finish","right side","start","interior","exterior"]
            TWO_BY_THICKNESS = 1.5
            INSULBEAM_DEPTH = 11.25
            BS_OFFSET = 1.4375
            BS_THICKNESS = 3.0
            #------------------------------------------------------
            # Panel constants
            SKIN_THICKNESS = 0.5
            EIGHT_FOOT_PANEL = 96.0
            TWENTY_FOUR_FOOT_PANEL = 288.0
            FOUR_FOOT_PANEL = 48.0
            
            #------------------------------------------------------
            # Roof & Wall constants
            HIP = 1
            VALLEY = -1
            FLUSH = 0
            PLUMB_CUT = true
            SQUARE_CUT = false
            GAP = 0.125
            STANDARD_SPACING = EIGHT_FOOT_PANEL + GAP
            FRACTIONAL_MIN = 0.25

            #------------------------------------------------------
            # Object constants
            ORIGIN_POINT = Geom::Point3d.new([0,0,0])
            MAX_VALUE = 99999.to_l


        end # SIP_structures
    end # Extensions
end # Sketchup