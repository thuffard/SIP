module Sketchup
    module Extensions
        module SIP_structures
            #SIP_carpenter is responsible drawing individual objects
            module SIP_carpenter
                #------------------------------------------------------
                def self.combine_wall_faces
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    SIP_tools.start_undo("Adding Components to a New Wall",true)
                    wall_elements = entities.add_group(selections)
                    wall_component = wall_elements.to_component
                    wall_component.name = "Complex Wall"
                    wall_component.definition.name = "Wall"
                    wall_component.set_attribute(SIP_DICTIONARY,TYPE,"Complex Wall")
                    wall_component.set_attribute(SIP_DICTIONARY,DEFINITION,"Wall")
                        puts("Creating Complex Wall")
                        new_wall = SIP_wall.new(type:"Complex Wall",object:wall_component)
                    new_wall.entities_in_object.each {|entity|
                        if entity.get_attribute(SIP_DICTIONARY,DEFINITION) == "Wall"
                            entity.explode
                        end # if
                    } # each
                    exterior_faces = new_wall.entities_in_object.select {|entity|
                        entity.get_attribute(SIP_DICTIONARY,TYPE) == "exterior"
                    } # each
                    puts("Found #{exterior_faces.count} exterior faces")

                    exterior_faces.sort! {|faceA,faceB|
                        if SIP_tools.highest_x?(faceA) > SIP_tools.highest_x?(faceB)
                            puts("return 1")
                            1
                        else
                            puts("return 1")
                            -1
                        end # if
                    }

                    mesh = Geom::PolygonMesh.new
                    face_count = 1
                    while face_count < exterior_faces.count
                        closest = SIP_tools.closets_two_points(exterior_faces[face_count-1],exterior_faces[face_count])
                        connection = SIP_tools.connection_face(closest,exterior_faces[face_count-1],exterior_faces[face_count])
                        polygon_index = mesh.add_polygon(connection)
                        puts("Connection Polygon: #{polygon_index}")
                        face_count += 1
                    end # while
                    
                    points = []
                    point_count = 0
                    exterior_faces.each {|face|
                        vertices = face.outer_loop.vertices
                        vertices.each {|point| 
                            points[point_count] = point.position
                            puts("          Adding a point to mesh: #{point.position}")
                            point_count += 1
                        } # each
                        polygon_index = mesh.add_polygon(points)
                        puts("Adding Polygon: #{polygon_index}")
                        points = []
                        point_count = 0
                    } # each
                    # Create a new group that we will populate with the mesh.
                    
                    new_face = new_wall.entities_in_object.add_group#Sketchup.active_model.active_entities.add_group 
                    smooth_flags = Geom::PolygonMesh::NO_SMOOTH_OR_HIDE
                    new_face.entities.add_faces_from_mesh(mesh, smooth_flags)
                    puts("Found #{new_face.entities.count} faces in New_Face")
                    faces = new_face.entities.select {|entity|entity.is_a?(Sketchup::Face)}
                    edges = []
                    edge_count = 0
                    faces.each {|face|
                        face.edges.each {|edge|
                            if edge.faces.count > 1
                                puts("Face edges: #{edge.faces.count}")
                                edges[edge_count] = edge
                                edge_count += 1
                            end #if
                        }
                    }
                    edges.uniq!
                    edges.each {|edge| edge.erase!}

                    #wall.add_faces(width,height,thickness)
                    SIP_tools.stop_undo
                end # combine_wall_faces
                #------------------------------------------------------
                def self.adjust_next_panel
                    selections = SIP_tools.get_selection
                    selections = selections.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION)=="SIP"}
                    if selections.count == 2
                        #UI.messagebox("Found two")
                        
                        primary = SIP_panel.new(object:selections[0])
                        target = SIP_panel.new(object:selections[1])
                        origin_pt = target.object.parent.insertion_point
                    
                        #puts("Left most for Primary: #{primary.left_most}")
                        puts("Right most for Primary: #{primary.right_most}")

                        puts("Left most for Target: #{target.left_most}")
                        #puts("Right most for Target: #{target.right_most}")
                        if target.left_most.distance(origin_pt) > primary.left_most.distance(origin_pt)
                            target_pt = target.left_most.to_a
                            primary_pt = primary.right_most.to_a
                            push = Math.hypot(SIP_tools.x_distance_2pts(target_pt,primary_pt),SIP_tools.y_distance_2pts(target_pt,primary_pt)) + 0.125
                            faces = target.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "left side"}
                            face = faces[0]
                            SIP_tools.start_undo("Shrink Panel",true)
                            face.pushpull(push)
                            SIP_tools.stop_undo
                        elsif target.right_most.distance(origin_pt) > primary.left_most.distance(origin_pt)
                            target_pt = target.right_most.to_a
                            primary_pt = primary.left_most.to_a
                            push = Math.hypot(SIP_tools.x_distance_2pts(target_pt,primary_pt),SIP_tools.y_distance_2pts(target_pt,primary_pt)) + 0.125
                            faces = target.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "right side"}
                            face = faces[0]
                            SIP_tools.start_undo("Shrink Panel",true)
                            face.pushpull(push)
                            SIP_tools.stop_undo
                        end #if
                    else 
                        UI.messagebox("ERROR MESSAGE: PLEASE SELECT 2 PANELS.  THE SECOND PANEL SELECTED WILL BE TRUNCATED AT THE END OF THE FIRST.  DIRECTION WILL BE IMPLIED, IF POSSIBLE")
                    end #if

                end #adjust_next_panel
                #------------------------------------------------------
                def self.flip_all_in_wall
                    entity = SIP_tools.get_first_selection
                    definition = entity.get_attribute("attributes", DEFINITION)
                    if definition == "Wall"
                        type = entity.get_attribute("attributes", TYPE)
                        wall =SIP_object.new(type:type,object:entity,definition:"Wall")                            
                        found_array = wall.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                        point = Geom::Point3d.new(wall.width/2,0,0)
                        tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                        found_array.each {|entity|entity.transform!(tr)}
                    else
                        UI.messagebox("ERROR MESSAGE: THE OBJECT YOU SELECTED NEEDS TO BE A WALL. FOUND: #{type}")
                    end # if                  
                end # flip_all_in_wall
                #------------------------------------------------------
                def self.bevel_object
                    model = Sketchup.active_model
                    entities = model.active_entities
                    selections = SIP_tools.get_selection
                    
                    # if a ComponentInstance is selected, draw a roof 
                    if selections.single_object? && (selections[0].is_a?(Sketchup::ComponentInstance))
                        selection = selections[0]
                        dict_def = selection.get_attribute(SIP_DICTIONARY,DEFINITION)
                        case dict_def
                        when "SIP"
                            puts("Found SIP")
                            primary = SIP_panel.new(object:selection)
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)=="exterior"}
                            face = faces.first
                            edges = face.outer_loop.edges

                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((primary.top.first.on_line?(line)) && (primary.top.last.on_line?(line)))
                            } # select
                            puts("Edges found #{edges.count}")
                            edge_to_move = edges.first
=begin                            
                            points = face.outer_loop.vertices
                            outer_points = SIP_tools.array_of_vertexes_to_array_of_array_points(points)
                            puts("Exterior skin:")
                            SIP_draftsman.display_vertices(points)
                            puts("Top: #{primary.top}")
=end
                            parent = SIP_roof.new(object:primary.parent)
                            puts("Parent: #{parent.object.definition.name}")
                            puts("Pitch: #{parent.pitch}")
                            puts("Thickness: #{primary.thickness}")

                            move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                            puts("Move by: #{move_by}")
                            trans = Geom::Transformation.translation([0,0,move_by])
                            primary.entities_in_object.transform_entities(trans, edges)
                            
                        when "Roof"
                            puts("Found Roof")
                            primary = SIP_roof.new(object:selection)
                            if primary.nil?
                                puts("Found NIL")
                            else
                                puts("Primary is a #{primary.object.typename}")
                                puts("of type: #{primary.object.get_attribute(SIP_DICTIONARY,TYPE)}")
                                faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)=="exterior"}
                                face = faces.first
                                points = face.outer_loop.vertices
                                outer_points = SIP_tools.array_of_vertexes_to_array_of_array_points(points)
                                puts("Exterior skin:")
                                trans = primary.object.transformation
                                points = points.transform! trans
                                SIP_draftsman.display_vertices(points)
                                puts("Pitch: #{primary.pitch}")
                                primary.top
                            end #if
                        when "SC2x"
                            puts("Found SC2x")
                            primary = SIP_2x.new(object:selection)
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)=="exterior"}
                            face = faces.first
                            edges = face.outer_loop.edges

                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((primary.right.first.on_line?(line)) && (primary.right.last.on_line?(line)))
                            } # select
                            puts("Edges found #{edges.count}")
                            edge_to_move = edges.first
                            parent = SIP_roof.new(object:primary.parent)
                            puts("Parent: #{parent.object.definition.name}")
                            puts("Pitch: #{parent.pitch}")
                            puts("Thickness: #{primary.thickness}")
                            move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                            puts("Move by: #{move_by}")
                            trans = Geom::Transformation.translation([move_by,0,0])
                            primary.entities_in_object.transform_entities(trans, edges)

                        when "BS"
                            puts("Found BS")
                            primary = SIP_bs.new(object:selection)
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)=="exterior"}
                            face = faces.first
                            edges = face.outer_loop.edges

                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((primary.right.first.on_line?(line)) && (primary.right.last.on_line?(line)))
                            } # select
                            puts("Edges found #{edges.count}")
                            edge_to_move = edges.first
                            parent = SIP_roof.new(object:primary.parent)
                            puts("Parent: #{parent.object.definition.name}")
                            puts("Pitch: #{parent.pitch}")
                            puts("Thickness: #{primary.thickness}")
                            move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                            puts("Move by: #{move_by}")
                            trans = Geom::Transformation.translation([move_by,0,0])
                            primary.entities_in_object.transform_entities(trans, edges)
                        else
                            puts("Unidentified Object")
                        end # case
                    end # if

                    # Translates to vertex of fascia
                    #@Transbotz = @Plyhalf * tan(@Phihip)
                    #l_trans1 = Geom::Transformation.new([0, -@Plyhalf, -@Transbotz])
                    #entities3.transform_entities(l_trans1, linebottom)
                end
            end # SIP_carpenter
        end # SIP_structures
    end # Extensions
end # Sketchup
