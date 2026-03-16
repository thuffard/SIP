
module TLH_Structures_LLC
    # Constants used in the SIP_structures module
    module SIP_structures
        #------------------------------------------------------
        # Debug constants
        DEBUG = false
        DEBUG_POINT_DETAIL = false
        DEBUG_FACE_DETAIL = false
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
        STICK_WALL_THICKNESS = "stick wall thickness"
        ROOF_THICKNESS = "roof thickness"
        ROOF_PITCH = "roof pitch"
        FLOOR_THICKNESS = "floor thickness"
        STANDARD_BEAM_DEPTH = "standard beam depth"
        EAVE_OVERHANG = "eave overhang"
        RIDGE_OVERHANG = "ridge overhang"
        LEFT_RAKE_OVERHANG = "left rake overhang"
        RIGHT_RAKE_OVERHANG = "right rake overhang"
        
        EAVE_STYLE = "eave style"
        RIDGE_STYLE = "ridge style"

        KS_SPLINE = 0
        BS_SPLINE = 1
        DOUBLE2X_SPLINE = 2
        SPLINE_TYPE = KS_SPLINE

        INTERIOR_FACE = "interior"
        EXTERIOR_FACE = "exterior"
        TOP_FACE = "top"
        BOTTOM_FACE = "bottom"
        
        SETUP_SCENCES = "setup scenes"
        DEFAULT_SCENES = ["Model","Panels","Panels - No Roof","Panels - No Walls","Structure","Surfaces","SIP Help"]

        AVAILABLE_BEAM_DEPTHS = [11.875,14,15,16,18,21,22.5,24]#"11 7/8''|14''|15''|16''|18''|21''|22 1/2''|24''"
        AVAILABLE_BEAM_THICKNESSES = [3.5,5.5]#"3 1/2''|5 1/2''"
        AVAILABLE_WALL_THICKNESSES = [4.5,4.625,6.5,6.625,8.25,10.25,12.25]#"4 1/2''|4 5/8''|6 1/2''|6 5/8"|8 1/4''|10 1/4''|12 1/4''"
        AVAILABLE_ROOF_THICKNESSES = [4.5,4.625,6.5,6.625,8.25,10.25,12.25]#"4 1/2''|4 5/8''|6 1/2''|6 5/8"|8 1/4''|10 1/4''|12 1/4''"
        AVAILABLE_FLOOR_THICKNESSES = [4.5,6.5,8.25,10.25,12.25]#"4 1/2''|6 1/2''|8 1/4''|10 1/4''|12 1/4''"
        AVAILABLE_STICK_WALL_THICKNESSES = [3.5,5.5,7.25,9.25,11.25]#"4 1/2''|6 1/2''|8 1/4''"

        YES = "Yes"
        NO = "No"  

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
        TWO_BY_SIX_WIDTH = 5.5
        TWO_BY_SIX_OFFSET = 2.6875
        KS_THICKNESS = 0.675
        KS_WIDTH = 3.0
        #------------------------------------------------------
        # Panel constants
        SKIN_THICKNESS = 0.5
        SEVEN_SIXTEENTHS = 0.4375
        EIGHT_FOOT_PANEL =  95.875#96 
        TWENTY_FOUR_FOOT_PANEL = 288
        FOUR_FOOT_PANEL = 47.875
        GAP = 0.125
        SIP_SEAL_BEADS = 1.25
        SIP_SEAL_LENGTH = 15.0
        SIP_TAPE_FACTOR = 3.0
        SIP_TAPE_LENGTH = 75.0
        
        #------------------------------------------------------
        # Roof & Wall constants
        HIP = 1
        VALLEY = -1
        FLUSH = 0
        PLUMB_CUT = true
        SQUARE_CUT = false
        STANDARD_SPACING = EIGHT_FOOT_PANEL + GAP
        LONG_SPACING = TWENTY_FOUR_FOOT_PANEL + GAP
        FRACTIONAL_MIN = 0.25 # (12*0.25) => 3"
        COPY_TO_RIGHT = "Right"
        COPY_TO_LEFT = "Left"

        #------------------------------------------------------
        # Window & Door constants
        STANDARD_HEADER_HEIGHT = "standard header height"
        WINDOW_JUST_BUCKS = "Just Bucks"
        WINDOW_PANEL_HEADER = "Panel Header with Kings"
        WINDOW_PANEL_HEADER_NO_KINGS = "Panel Header No Kings"
        WINDOW_BEAM_HEADER = "Beam Header"
        WINDOW_ONLY = "Just Window"
        WINDOW_OPTIONS = WINDOW_JUST_BUCKS+"|"+WINDOW_PANEL_HEADER+"|"+WINDOW_PANEL_HEADER_NO_KINGS+"|"+WINDOW_BEAM_HEADER+"|"+WINDOW_ONLY
        #------------------------------------------------------
        # echase constants
        CHASE_RADIUS = 0.75
        CHASE_IN_ROOF = "chase in roof"
        CHASE_IN_FLOOR = "chase in floor"
        CHASE_IN_WALL = "chase in wall"
        CHASE_OUTLET_HEIGHT = 16.0
        CHASE_SWITCH_HEIGHT = 48.0
        CHASE_V1_OFFSET = 24.0
        CHASE_V2_OFFSET = 72.0

        #------------------------------------------------------
        # Object constants
        ORIGIN_POINT = Geom::Point3d.new([0,0,0])
        MAX_VALUE = 99999.to_l
        MIN_TOLERANCE = 0.015625
        #------------------------------------------------------
        # Layer constants
        DEFAULT_LAYERS = ["1 - Ceiling","1 - Roof","1 - Floors","1 - Walls - Interior","1 - Walls - Exterior","1 - Walls - Sides","2 - Building Element - Walls","2 - Building Element - Roofs","2 - Building Element - Floors","2 - Building Element - Floor Assemblies","4 - Doors","4 - Electrical Chases","4 - Windows","4 - Windows/Doors","5 - Engineered Lumber","5 - Framing","5 - Panels - Floors","5 - Panels - Roof","5 - Panels - Walls","5 - Panframing","5 - Sheathing","5 - Subfloor","99 - Gridlines","99 - Nothing","99 - Plans","99 - SIP Help"]
        CAMERA_LOCATION = 1
        DRAWING_STYLE = 2
        SHADOW_SETTINGS = 4
        AXES_LOCATIOIN = 8
        HIDDEN_GEOMETRY = 16
        VISIBLE_LAYERS = 32
        ACTIVE_SECTION_PLANES = 64

        #------------------------------------------------------
        # 

    end # SIP_structures
end # TLH_Structures_LLC