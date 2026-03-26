module TLH_Structures_LLC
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
            def self.order_selected_panels(selections)
                selections = SIP_tools.get_selection
                selections = selections.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION)=="SIP"}
                if selections.count == 2
                    selections = selections.sort_by {|entity| SIP_draftsman.instance_number(entity)}
                    first = selections[0]
                    second = selections[1]

                    prompts = ["Panel to Move:"]
                    defaults = [first.definition.name]
                    choices = first.definition.name + "|" + second.definition.name
                    list = [choices]                    
                    input = UI.inputbox(prompts, defaults, list, "Select Panel to Move")
                    if not(input == false)
                        if input[0] == first.definition.name
                            return_value = [SIP_panel.new(object:first),SIP_panel.new(object:second)]
                        else
                            return_value = [SIP_panel.new(object:second),SIP_panel.new(object:first)]
                        end # if
                    else
                        puts("User canceled process")
                    end #if
                    return return_value
                else
                    UI.messagebox("ERROR MESSAGE#{self}: PLEASE SELECT 2 PANELS.  #{selection.count} PANEL(S) WERE SELECTED.")
                    return nil
                end #if
            end # order_selected_panels
            #------------------------------------------------------
            def self.swap_panel_positions!
                selections = SIP_tools.get_selection
                selections = selections.select {|entity| entity.get_attribute(SIP_DICTIONARY,DEFINITION)=="SIP"}
                if selections.count == 2
                    SIP_tools.start_undo("Swap Panels",true)
                    first_panel = SIP_panel.new(object:selections.first)
                    second_panel = SIP_panel.new(object:selections.last)
                    where = self.relative_position(first_panel,second_panel,first_panel.object.parent)
                    puts("Panel [#{first_panel.definition_name}] is #{where} of Panel [#{second_panel.definition_name}]") if DEBUG

                    if where == "to the right"
                        start_pt = second_panel.top.first.transform! second_panel.object.transformation
                        finish_pt = second_panel.top.last.transform! second_panel.object.transformation 
                        x_offset = start_pt.x - finish_pt.x
                        y_offset = start_pt.y - finish_pt.y
                        puts("X Offset: #{x_offset}")
                        puts("Y Offset: #{y_offset}")
                        move_by = [x_offset,y_offset,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        first_panel.object.transform! move_transformation

                        start_pt = first_panel.top.first.transform! first_panel.object.transformation
                        finish_pt = first_panel.top.last.transform! first_panel.object.transformation 
                        x_offset = start_pt.x - finish_pt.x
                        y_offset = start_pt.y - finish_pt.y
                        puts("X Offset: #{x_offset}")
                        puts("Y Offset: #{y_offset}")
                        move_by = [x_offset,y_offset,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        second_panel.object.transform! move_transformation
                    else
                        start_pt = second_panel.top.last.transform! second_panel.object.transformation
                        finish_pt = second_panel.top.first.transform! second_panel.object.transformation 
                        x_offset = start_pt.x - finish_pt.x
                        y_offset = start_pt.y - finish_pt.y
                        puts("X Offset: #{x_offset}")
                        puts("Y Offset: #{y_offset}")
                        move_by = [x_offset,y_offset,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        first_panel.object.transform! move_transformation

                        start_pt = first_panel.top.first.transform! first_panel.object.transformation
                        finish_pt = first_panel.top.last.transform! first_panel.object.transformation 
                        x_offset = start_pt.x - finish_pt.x
                        y_offset = start_pt.y - finish_pt.y
                        puts("X Offset: #{x_offset}")
                        puts("Y Offset: #{y_offset}")
                        move_by = [x_offset,y_offset,0]
                        move_transformation = Geom::Transformation.new(move_by)
                        second_panel.object.transform! move_transformation
                    end # if
                    SIP_tools.stop_undo
                else
                    UI.messagebox("ERROR MESSAGE#{self}: PLEASE SELECT 2 PANELS.  #{selections.count} PANEL(S) WERE SELECTED.")
                end # if
            end # swap_panel_positions!
            #------------------------------------------------------
            def self.move_next_panel!
                selections = SIP_tools.get_selection
                found = self.order_selected_panels(selections)
                if not(found.nil?) 
                    panel_to_edit = found.first
                    stationary_panel = found.last
                    panel_to_edit_trans = panel_to_edit.object.transformation
                    stationary_panel_trans = stationary_panel.object.transformation
                    
                    where = self.relative_position(panel_to_edit,stationary_panel,stationary_panel.object.parent)
                    puts("Panel to Move [#{panel_to_edit.definition_name}] is #{where} of Stationary Panel #{stationary_panel.definition_name}") if DEBUG

                    SIP_tools.start_undo("Move Panel",true)

                    case where

                        when "on left edge","outside"
                            panel_to_edit_pt = panel_to_edit.right_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.left_most.transform! stationary_panel_trans
                            x_offset = stationary_panel_pt.x- panel_to_edit_pt.x
                            y_offset = stationary_panel_pt.y - panel_to_edit_pt.y
                            angle_in_radians = SIP_tools.pitch_plumb_angle(12*(x_offset/y_offset))
                            puts("Angle: #{angle_in_radians.radians}") if DEBUG
                            x_gap = GAP*Math.sin(angle_in_radians)
                            y_gap = GAP*Math.cos(angle_in_radians)                       
                            puts("Move x: #{(x_offset).inch}  #{x_gap}") if DEBUG
                            puts("Move y: #{(y_offset).inch} + #{y_gap}") if DEBUG
                            move_by = [x_offset+x_gap,y_offset+y_gap,0]
                        when "on right edge"
                            panel_to_edit_pt = panel_to_edit.left_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.right_most.transform! stationary_panel_trans
                            x_offset = stationary_panel_pt.x - panel_to_edit_pt.x
                            y_offset = stationary_panel_pt.y - panel_to_edit_pt.y
                            angle_in_radians = SIP_tools.pitch_plumb_angle(12*(x_offset/y_offset))
                            puts("Angle: #{angle_in_radians.radians}") if DEBUG
                            x_gap = GAP*Math.sin(angle_in_radians)
                            y_gap = GAP*Math.cos(angle_in_radians)                         
                            puts("Move x: #{(x_offset).inch}  #{x_gap}") if DEBUG
                            puts("Move y: #{(y_offset).inch} + #{y_gap}") if DEBUG
                            move_by = [x_offset+x_gap,y_offset+y_gap,0]
                    end # case
                    
                    move_transformation = Geom::Transformation.new(move_by)
                    panel_to_edit.object.transform! move_transformation
                    SIP_tools.stop_undo
                end #if                    
            end # move_next_panel!
            #------------------------------------------------------
            def self.adjust_next_panel!
                selections = SIP_tools.get_selection
                found = self.order_selected_panels(selections)
                if not(found.nil?)
                    panel_to_edit = found.first
                    stationary_panel = found.last
                    
                    panel_to_edit_trans = panel_to_edit.object.transformation
                    stationary_panel_trans = stationary_panel.object.transformation
                    
                    where = self.relative_position(panel_to_edit,stationary_panel,stationary_panel.object.parent)
                    puts("Panel to Edit [#{panel_to_edit.definition_name}] is #{where} of Stationary Panel #{stationary_panel.definition_name}") #if DEBUG

                    case where
                        when "on left edge","outside"
                            original_width = panel_to_edit.width
                            panel_to_edit_pt = panel_to_edit.right_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.left_most.transform! stationary_panel_trans
                            push = Math.hypot(SIP_tools.x_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a),SIP_tools.y_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a)) + GAP
                            puts("Push: #{push.inch}")
                            faces = panel_to_edit.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "right side"}
                            if faces.nil?
                                UI.messagebox("ERROR MESSAGE #{self}: THE PANEL #{panel_to_edit.object.definition_name} DOES NOT HAVE A 'right side' ATTRIBUTE.  PLEASE MAKE THE APPROPRIATE MODIFICATION TO THE PANEL.")
                            else
                                face = faces[0]
                                SIP_tools.start_undo("Shrink Panel",true)
                                face.pushpull(push)
                                if where == "outside"
                                    new_panel = SIP_builder.add_panel_next_to_current(panel_to_edit,COPY_TO_RIGHT,original_width-panel_to_edit.width-stationary_panel.width-GAP)

                                    move_by = [(stationary_panel.current_location.x+stationary_panel.width+GAP),0,0]
                                    move_transformation = Geom::Transformation.new(move_by)
                                    new_panel.object.move! move_transformation

                                end #if
                                    SIP_tools.stop_undo
                            end # if
                        when "on right edge"
                            panel_to_edit_pt = panel_to_edit.left_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.right_most.transform! stationary_panel_trans
                            push = Math.hypot(SIP_tools.x_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a),SIP_tools.y_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a)) + GAP
                            puts("Push: #{push.inch}")
                            faces = panel_to_edit.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "left side"}
                            if faces.nil?
                                UI.messagebox("ERROR MESSAGE #{self}: THE PANEL #{panel_to_edit.object.definition_name} DOES NOT HAVE A 'right side' ATTRIBUTE.  PLEASE MAKE THE APPROPRIATE MODIFICATION TO THE PANEL.")
                            else
                                face = faces[0]
                                SIP_tools.start_undo("Shrink Panel",true)
                                face.pushpull(push)
                                SIP_tools.stop_undo
                            end # if
                        when "to the left"
                            # panel_to_edit is fully to the left of stationary_panel with a gap;
                            # expand panel_to_edit's right face to be GAP away from stationary_panel's left face
                            panel_to_edit_pt = panel_to_edit.right_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.left_most.transform! stationary_panel_trans
                            dist = Math.hypot(SIP_tools.x_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a),SIP_tools.y_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a))
                            push = dist - GAP
                            puts("Push (expand right): #{push.inch}")
                            faces = panel_to_edit.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "right side"}
                            if faces.nil? || faces.empty?
                                UI.messagebox("ERROR MESSAGE #{self}: THE PANEL #{panel_to_edit.object.definition_name} DOES NOT HAVE A 'right side' ATTRIBUTE.  PLEASE MAKE THE APPROPRIATE MODIFICATION TO THE PANEL.")
                            else
                                face = faces[0]
                                SIP_tools.start_undo("Expand Panel",true)
                                face.pushpull(push)
                                SIP_tools.stop_undo
                            end # if
                        when "to the right"
                            # panel_to_edit is fully to the right of stationary_panel with a gap;
                            # expand panel_to_edit's left face to be GAP away from stationary_panel's right face
                            panel_to_edit_pt = panel_to_edit.left_most.transform! panel_to_edit_trans
                            stationary_panel_pt = stationary_panel.right_most.transform! stationary_panel_trans
                            dist = Math.hypot(SIP_tools.x_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a),SIP_tools.y_distance_2pts(panel_to_edit_pt.to_a,stationary_panel_pt.to_a))
                            push = dist - GAP
                            puts("Push (expand left): #{push.inch}")
                            faces = panel_to_edit.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE) == "left side"}
                            if faces.nil? || faces.empty?
                                UI.messagebox("ERROR MESSAGE #{self}: THE PANEL #{panel_to_edit.object.definition_name} DOES NOT HAVE A 'left side' ATTRIBUTE.  PLEASE MAKE THE APPROPRIATE MODIFICATION TO THE PANEL.")
                            else
                                face = faces[0]
                                SIP_tools.start_undo("Expand Panel",true)
                                face.pushpull(push)
                                SIP_tools.stop_undo
                            end # if
                    end # case
                end #if
            end #adjust_next_panel!
            #------------------------------------------------------
            # returns "to the left", "to the right","on left edge", "on right edge",
            # "inside",and "outside" relative to the first panel to the second panel
            def self.relative_position(first,second,in_entity)
                left_origin = in_entity.insertion_point.to_a
                first_left = first.left_most.transform! first.object.transformation
                first_left = first_left.to_a
                first_left_distance = Math.hypot(SIP_tools.x_distance_2pts(first_left,left_origin),SIP_tools.y_distance_2pts(first_left,left_origin))
                puts("First Left Distance: #{first_left_distance.inch}") #if DEBUG

                first_right = first.right_most.transform! first.object.transformation
                first_right = first_right.to_a
                first_right_distance = Math.hypot(SIP_tools.x_distance_2pts(first_right,left_origin),SIP_tools.y_distance_2pts(first_right,left_origin))
                puts("First Right Distance: #{first_right_distance.inch}") #if DEBUG

                second_left = second.left_most.transform! second.object.transformation
                second_left = second_left.to_a
                second_left_distance = Math.hypot(SIP_tools.x_distance_2pts(second_left,left_origin),SIP_tools.y_distance_2pts(second_left,left_origin))
                puts("Second Left Distance: #{second_left_distance.inch}") #if DEBUG

                second_right = second.right_most.transform! second.object.transformation
                second_right = second_right.to_a
                second_right_distance = Math.hypot(SIP_tools.x_distance_2pts(second_right,left_origin),SIP_tools.y_distance_2pts(second_right,left_origin))
                puts("Second Right Distance: #{second_right_distance.inch}") #if DEBUG

                # first is to the left of second (includes both touching and gap cases)
                puts("FR[#{first_right_distance}]==SL[#{second_left_distance}] ->[#{first_right_distance < second_left_distance + MIN_TOLERANCE}]")
                if first_right_distance < second_left_distance + MIN_TOLERANCE
                    return "to the left"
                elsif first_left_distance >= second_right_distance
                    return "to the right"
                elsif (first_left_distance < second_left_distance) && (first_right_distance > second_left_distance) && (first_right_distance <= second_right_distance) 
                    return "on left edge"
                elsif (first_left_distance > second_left_distance) && (first_left_distance < second_right_distance) && (first_right_distance > second_right_distance)
                    return "on right edge"
                elsif (first_left_distance>second_left_distance) && (first_right_distance < second_right_distance)
                    return "inside"
                elsif (first_left_distance<second_left_distance) && (first_right_distance > second_right_distance)
                    return "outside"
                end # if 

            end # relative_position
            #------------------------------------------------------
            def self.reverse_order_of_panels!
                entity = SIP_tools.get_first_selection
                definition = entity.get_attribute(SIP_DICTIONARY, DEFINITION)
                SIP_tools.start_undo("Flip Objects",true)
                if definition == "Wall"
                    type = entity.get_attribute(SIP_DICTIONARY, TYPE)
                    wall =SIP_wall.new(type:type,object:entity,definition:definition)                            
                    found_array = wall.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                    point = Geom::Point3d.new(wall.width/2,0,0)
                    tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                    found_array.each {|entity|entity.transform!(tr)}
                elsif definition == "Roof"
                    type = entity.get_attribute(SIP_DICTIONARY, TYPE)
                    roof =SIP_roof.new(type:type,object:entity,definition:definition)                            
                    found_array = roof.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                    point = Geom::Point3d.new(roof.width/2,0,0)
                    tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                    found_array.each {|entity|entity.transform!(tr)}
                elsif definition == "Floor"
                    type = entity.get_attribute(SIP_DICTIONARY, TYPE)
                    floor =SIP_floor.new(type:type,object:entity,definition:definition)
                    found_array = floor.entities_in_object.select {|entity| entity.is_a?(Sketchup::ComponentInstance)}
                    point = Geom::Point3d.new(floor.width/2,0,0)
                    tr = Geom::Transformation.scaling(point,-1.0,1.0,1.0)
                    found_array.each {|entity|entity.transform!(tr)}
                else
                    UI.messagebox("ERROR MESSAGE: THE OBJECT YOU SELECTED NEEDS TO BE A WALL. FOUND: #{type}")
                end # if                  
                SIP_tools.stop_undo
            end # reverse_order_of_panels
            #------------------------------------------------------
            def self.bevel_object
                model = Sketchup.active_model
                entities = model.active_entities
                selections = SIP_tools.get_selection
                
                # if a ComponentInstance is selected, draw a roof 
                if selections.single_object? && (selections[0].is_a?(Sketchup::ComponentInstance))
                    selection = selections[0]
                    dict_def = selection.get_attribute(SIP_DICTIONARY,DEFINITION)
                    layer_def = selection.layer.name
                    puts("Dict Definition: #{dict_def} Layer: #{layer_def}")
                    case dict_def
                    when "SIP"
                        case layer_def
                        when "5 - Panels - Walls"
                            puts("Found Wall")
                            primary = SIP_panel.new(object:selection)
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==INTERIOR_FACE}
                            face = faces.first
                            edges = face.outer_loop.edges
                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((primary.top_interior_face.first.on_line?(line)) && (primary.top_interior_face.last.on_line?(line)))
                            } # select
                            edge_to_move = edges.first
                            pitch = SIP_designer.pitch_prompt.first
                            move_by = SIP_tools.pitch_opposite(pitch,primary.thickness)
                            trans = Geom::Transformation.translation([0,0,move_by])
                            primary.entities_in_object.transform_entities(trans, edges)
                        when "5 - Panels - Roof"
                            puts("Found Roof")
                            primary = SIP_panel.new(object:selection)
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                            face = faces.first
                            edges = face.outer_loop.edges
                            edges = edges.select {|edge| 
                                line = [edge.start,edge.end]
                                ((primary.top.first.on_line?(line)) && (primary.top.last.on_line?(line)))
                            } # select
                            parent = SIP_roof.new(object:primary.parent)
                            move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                            trans = Geom::Transformation.translation([0,0,move_by])
                            primary.entities_in_object.transform_entities(trans, edges)
                        end #case
                    when "Roof"
                        puts("Found Roof")
                        primary = SIP_roof.new(object:selection)
                        if primary.nil?
                            puts("Found NIL")
                        else
                            puts("Ridge Style: #{primary.ridge_style}")
                            if primary.ridge_style == SQUARE_CUT #PLUMB_CUT
                                faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                                face = faces.first
                                edges = face.outer_loop.edges
                                puts("Top: #{primary.top}")
                                edges = edges.select {|edge| 
                                    line = [edge.start,edge.end]
                                    ((primary.top.first.on_line?(line)) && (primary.top.last.on_line?(line)))
                                } # select
                                puts("Eave: #{primary.eave}")
                                puts("Ridge: #{primary.ridge}")
                                #pitch = SIP_tools.pitch(primary.eave,primary.ridge)
                                move_by = SIP_tools.pitch_opposite(primary.pitch,primary.thickness)
                                puts("Pitch: #{primary.pitch}")
                                puts("Move by: #{move_by}")
                                trans = Geom::Transformation.translation([0,0,-move_by])
                                
                                primary.entities_in_object.transform_entities(trans, edges)
                            else
                            end #if
=begin
                            faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                            face = faces.first
                            points = face.outer_loop.vertices
                            outer_points = SIP_tools.array_of_vertexes_to_array_of_array_points(points)
                            trans = primary.object.transformation
                            points = points.transform! trans
                            SIP_draftsman.display_vertices(points)
                            primary.top

=end
                        end #if
                    when "SC2x"
                        puts("Found SC2x")
                        primary = SIP_2x.new(object:selection)
                        faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                        face = faces.first
                        edges = face.outer_loop.edges

                        edges = edges.select {|edge| 
                            line = [edge.start,edge.end]
                            ((primary.right.first.on_line?(line)) && (primary.right.last.on_line?(line)))
                        } # select
                        edge_to_move = edges.first
                        parent = SIP_roof.new(object:primary.parent)
                        move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                        trans = Geom::Transformation.translation([move_by,0,0])
                        primary.entities_in_object.transform_entities(trans, edges)
                    when "BS"
                        puts("Found BS")
                        primary = SIP_bs.new(object:selection)
                        faces = primary.entities_in_object.select {|entity| entity.get_attribute(SIP_DICTIONARY,TYPE)==EXTERIOR_FACE}
                        face = faces.first
                        edges = face.outer_loop.edges

                        edges = edges.select {|edge| 
                            line = [edge.start,edge.end]
                            ((primary.right.first.on_line?(line)) && (primary.right.last.on_line?(line)))
                        } # select
                        edge_to_move = edges.first
                        parent = SIP_roof.new(object:primary.parent)
                        move_by = SIP_tools.pitch_opposite(parent.pitch,primary.thickness)
                        trans = Geom::Transformation.translation([move_by,0,0])
                        primary.entities_in_object.transform_entities(trans, edges)
                    else
                        puts("Unidentified Object")
                    end # case
                end # if
            end # bevel_object
        end # SIP_carpenter
    end # SIP_structures
end # TLH_Structures_LLC
