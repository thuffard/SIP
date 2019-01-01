require 'sketchup.rb'

class SIP_wall
    attr_reader :type
    def initialize
        @type = :type || default_type
    end
    def default_type
        "Wall"
    end
    def type
        @type
    end # type
    def instance=(length,height,thickness)
        #get model information & create base group
        model = Sketchup.active_model
        layers = model.layers
        entities = model.active_entities
        group = entities.add_group
        group_entities = group.entities
        wall_group = group_entities.add_group
        @instance = wall_group.to_component
        parent = @instance.definition.entities
        add_wall_faces(parent,length,height,thickness)
        return @instance
    end
    def add_wall_faces(parent,length, height, thickness)
        #defaul insertion point
        x = 0
        y = -thickness
        z = 0
        
        #add exterior walls
        pts = []
        pts[0] = [x,y,z]
        pts[1] = [x+length,y,z]
        pts[2] = [x+length,y,z+height]
        pts[3] = [x,y,z+height]
        face = SIP_utilities.add_face(parent,pts,"ex_wall",false)
        face.layer = SIP_utilities.add_layer("1 - Walls - Exterior")
               
        #add interior walls
        pts[0] = [x,y+thickness,z]
        pts[1] = [x+length,y+thickness,z]
        pts[2] = [x+length,y+thickness,z+height]
        pts[3] = [x,y+thickness,z+height]
        face = SIP_utilities.add_face(parent,pts,"in_wall",true)
        face.layer = SIP_utilities.add_layer("1 - Walls - Interior")
        
        #add side right
        pts[0] = [x+length,y,z]
        pts[1] = [x+length,y+thickness,z]
        pts[2] = [x+length,y+thickness,z+height]
        pts[3] = [x+length,y,z+height]
        face = SIP_utilities.add_face(parent,pts,"side_wall",false)
        face.layer = SIP_utilities.add_layer("1 - Walls - Right")
        
        #add side left
        pts[0] = [x,y,z]
        pts[1] = [x,y+thickness,z]
        pts[2] = [x,y+thickness,z+height]
        pts[3] = [x,y,z+height]
        face = SIP_utilities.add_face(parent,pts,"side_wall",false)
        face.layer = SIP_utilities.add_layer("1 - Walls - Left")
        
        #add side top
        pts[0] = [x,y,z+height]
        pts[1] = [x,y+thickness,z+height]
        pts[2] = [x+length,y+thickness,z+height]
        pts[3] = [x+length,y,z+height]
        face = SIP_utilities.add_face(parent,pts,"side_wall",false)
        face.layer = SIP_utilities.add_layer("1 - Walls - Top")
        
        #add side bottom
        pts[0] = [x,y,z]
        pts[1] = [x,y+thickness,z]
        pts[2] = [x+length,y+thickness,z]
        pts[3] = [x+length,y,z]
        face = SIP_utilities.add_face(parent,pts,"side_wall",false)
        face.layer = SIP_utilities.add_layer("1 - Walls - Bottom")
    end # add_wall
end