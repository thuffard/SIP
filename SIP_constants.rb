# Constants used in the SIP_structures module
module Sketchup
    module Extensions
        module SIP_structures
            #------------------------------------------------------
            #Designer constants
            VERTICAL = "Vertical"
            HORIZONTAL = "Horizontal"
            SIP_DICTIONARY = "SIP_attributes"
            TYPE = "type"
            DEFINITION = "definition"
            #------------------------------------------------------
            #Window & Door constants
            DOOR_WINDOW_SIDE_NAMES = ["left jamb","header","right jamb","sill","interior","exterior"]

            #------------------------------------------------------
            #lumber constants
            START = 0
            FINISH = 1
            LUMBER_SIDE_NAMES = ["left side","finish","right side","start","interior","exterior"]

            #------------------------------------------------------
            #roof & wall constants
            HIP = 1
            VALLEY = -1
            FLUSH = 0
            PLUMB_CUT = true
            SQUARE_CUT = false
            TWO_BY_THICKNESS = 1.5
            SKIN_THICKNESS = 0.5
            EIGHT_FOOT_PANEL = 96.0
            TWENTY_FOUR_FOOT_PANEL = 288.0
            FOUR_FOOT_PANEL = 48.0
            GAP = 0.125
            STANDARD_SPACING = EIGHT_FOOT_PANEL + GAP
            BS_OFFSET = 1.4375
            BS_THICKNESS = 3.0
            FRACTIONAL_MIN = 0.25

            #------------------------------------------------------
            #object constants
            ORIGIN_POINT = Geom::Point3d.new([0,0,0])
            MAX_VALUE = 99999.to_l


        end # SIP_structures
    end # Extensions
end # Sketchup