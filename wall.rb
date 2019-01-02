# SIP_wall class used to walls
module Sketchup
    module Extensions
        module SIP_structures
            class SIP_wall
                attr_reader :type, :exterior_layer, :interior_layer
                def initialize(type:,exterior_layer:"1 - Walls - Exterior",interior_layer:"1 - Walls - Interior")
                    @type = type
                    @exterior_layer = exterior_layer
                    @interior_layer = interior_layer
                end # initialize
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
                def type
                    @type
                end # type
                #------------------------------------------------------
                def wall_instance
                    @wall_instance
                end
                #------------------------------------------------------
                def new_wall(length,height,thickness)
                    #get model information & create base group
                    model = Sketchup.active_model
                    layers = model.layers
                    parent = model.active_entities

#                    add wall_group wrapper to parent
                    wall_group = parent.add_group
                    wall_entities = wall_group.entities

                    add_wall_faces(wall_entities,length,height,thickness)
                    @wall_instance = wall_group.to_component
                    @wall_instance.layer = SIP_utils.add_layer("2 - Building Element - Walls")
                    @wall_instance.definition.name=("Wall")
                    @wall_instance.name = (@type)
                    return @wall_instance
                end
                #------------------------------------------------------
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
                    face = SIP_utilities.add_face(parent,pts,"in_wall",true)
                    face.layer = SIP_utilities.add_layer(self.interior_layer)
                        
                    #add interior walls
                    pts[0] = [x,y+thickness,z]
                    pts[1] = [x+length,y+thickness,z]
                    pts[2] = [x+length,y+thickness,z+height]
                    pts[3] = [x,y+thickness,z+height]
                    face = SIP_utilities.add_face(parent,pts,"ex_wall",false)
                    face.layer = SIP_utilities.add_layer(self.exterior_layer)
                    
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
                #------------------------------------------------------
                def height
                    exterior = self.find_faces(self.exterior_layer).first
                    exterior_pts = exterior.vertices
                    array = SIP_utils.vertices_to_array_pts(exterior_pts)
                    top_plate = SIP_utils.max_points(array,"")
                    bottom_plate = SIP_utils.min_points(array,"")
                    height = SIP_utils.z_distance_2pts(bottom_plate.first,top_plate.first)
                    return height
            
                end # height
                #------------------------------------------------------
                def width
                    exterior = self.find_faces(self.exterior_layer).first
                    exterior_pts = exterior.vertices
                    array = SIP_utils.vertices_to_array_pts(exterior_pts)
                    bottom_plate = SIP_utils.min_points(array,"")
                    width = SIP_utils.x_distance_2pts(bottom_plate.first,bottom_plate.last)
                    return width
                end # width
                #------------------------------------------------------
                def thickness
                    exterior = self.find_faces(self.exterior_layer).first
                    exterior_pts = exterior.vertices
                    exterior_pt = exterior_pts.first

                    interior = self.find_faces(self.interior_layer).first
                    thickness = exterior_pt.position.distance_to_plane(interior.plane)
                    return thickness
                end # thickness
                #------------------------------------------------------
                def find_faces(layer_name)
                    found = self.in_wall.select {|entity| entity.layer.name == layer_name}
                    return found
                end # find_faces
                #------------------------------------------------------
                def in_wall
                    @wall_instance.definition.entities
                end
            end # SIP_wall
        end # SIP_structures
    end # Extensions
end # Sketchup