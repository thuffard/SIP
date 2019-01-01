require 'sketchup.rb'
require 'SIP/SIP_utilities.rb'

module SIP_2x  
    def self.add_2x(parent, definition, instance, length, thickness, width, x, y, z)
        
        #add a group to the parent group
        group = parent.add_group
        group_entities = group.entities
    
        #add side bottom
        pts = []
        pts[0] = [x,y,z]
        pts[1] = [x,y+width,z]
        pts[2] = [x+length,y+width,z]
        pts[3] = [x+length,y,z]
        
        face = SIP_utilities.add_face(group_entities,pts,"2x_wood",false)
        
        #pull up face to create 2x
        face.pushpull(-thickness,false)
        
        #make group into a component
        component = group.to_component
        component.layer = SIP_utilities.add_layer("5 - PanFraming")
        component.name = instance
        name = component.definition.name = definition
        return component
    end # add_2x
    #--------------------------------------
    def self.add_2x_by_points(parent, definition, instance, pts, thickness)
        #add a group to the parent group
        group = parent.add_group
        group_entities = group.entities
        
        #add skin 1 and then pushpull
        face = SIP_utilities.add_face(group_entities,pts,"2x_wood",false)
        face.pushpull(thickness,false)
        
        #make group into a component
        component = group.to_component
        component.layer = SIP_utilities.add_layer("5 - PanFraming")
        component.name = instance
        name = component.definition.name = definition
        return component
    end # add_2x_by_points
    #--------------------------------------
    def self.rotate(component,x,y,z,radians,rotate_pt)
        vector = Geom::Vector3d.new(x,y,z)
        rotation_transformation = Geom::Transformation.rotation(rotate_pt, vector, radians)
        if component.is_a?(Sketchup::ComponentInstance)
            component.transform! rotation_transformation
        end # if
        return component
    end #rotate
    #--------------------------------------
    # Reload extension by running this method from the Ruby Console:
    # Example::SIP_2x.reload
    def self.reload
        SIP_utilities.reload(self)
    end # reload
end # SIP_2x

