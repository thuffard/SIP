module TLH_Structures_LLC
    module SIP_structures
        # General methods
        module SIP_tools
            #------------------------------------------------------
            def self.print_point(point)
                puts("Point: (#{point.x},#{point.y},#{point.z})")
            end #print_point
            #------------------------------------------------------
            def self.array_of_vertexes_to_array_of_array_points(array_of_points)
                count = 0
                array_of_array_points = []
                array_of_points.each {|point|
                    array_of_array_points[count] = point.position.to_a
                    count +=1
                } # each
                return array_of_array_points
            end #array_of_vertexes_to_array_of_array_points
            #------------------------------------------------------
            def self.array_of_array_points_to_array_of_point(array_of_array_points)
                count = 0
                array_of_points = []
                array_of_array_points.each {|point|
                    array_of_points[count] = self.array_to_point(point)
                    count +=1
                } # each
                return array_of_points
            end #array_of_array_points_to_array_of_point
            #------------------------------------------------------
            def self.point_to_array(point)
                point_new = []
                point_new[0] = point.x
                point_new[1] = point.y
                point_new[2] = point.z

                return point_new
            end #array_to_point
            #------------------------------------------------------
            def self.array_to_point(point)
                point_new = Geom::Point3d.new(point[0],point[1], point[2])
                return point_new
            end #array_to_point
            #------------------------------------------------------
            def self.edge_to_point_array(edge)
                return_value = []
                return_value[0] = edge.start.position.to_a
                return_value[1] = edge.end.position.to_a

                return return_value
            end # edge_to_point_array
            #------------------------------------------------------
            def self.vertices_to_array_pts(vertices)
                count = 0
                array = []
                vertices.each {|vertex|
                    position = vertex.position
                    array[count] = position.to_a
                    count +=1
                }
                return array
            end # vertices_to_array_pts
            #------------------------------------------------------
            def self.line(start,finish)
                line_new = [self.array_to_point(start),self.array_to_point(finish)]
                return line_new
            end # line
            #------------------------------------------------------
            def self.gable_center_line(eave,ridge)
                if self.distance_2pts(ridge.first,ridge.last) == self.distance_2pts(eave.first,eave.last)
                    #puts("EQUAL")
                    mid_eave = Geom::Point3d.linear_combination(0.5, eave.first, 0.5, eave.last)
                    mid_ridge = mid_eave.project_to_line(self.line(ridge.first,ridge.last))
                    #puts("Mid_eave: #{mid_eave}")
                    #puts("Mid_ridge: #{mid_ridge}")    
                elsif self.distance_2pts(ridge.first,ridge.last) < self.distance_2pts(eave.first,eave.last)
                    # if ridge is less than eave
                    mid_ridge = Geom::Point3d.linear_combination(0.5, ridge.first, 0.5, ridge.last)
                    mid_eave = mid_ridge.project_to_line(self.line(eave.first,eave.last))
                else
                    # if eave is less than ridge
                    mid_eave = Geom::Point3d.linear_combination(0.5, eave.first, 0.5, eave.last)
                    mid_ridge = mid_eave.project_to_line(self.line(ridge.first,ridge.last))
                end # if
                mid_eave = mid_eave.to_a
                mid_ridge = mid_ridge.to_a
                center_line = []
                center_line = [mid_eave,mid_ridge]
                return center_line
            end # gable_center
            #------------------------------------------------------
            # eave & ridge are two deep arrays 
            def self.floor_quadrant(corners)
                if corners.first.y == corners.last.y
                    return_value = "Square"
                elsif corners.first.y < corners[2].y
                    return_value = "NorthEast"
                elsif corners.first.y > corners[2].y
                    return_value = "SouthEast"
                else
                    UI.message("ERROR MESSAGE#{self}:QUADRANT CALC DID NOT FIND A VALID QUADRANT")
                end # if

                puts("Quadrant: #{return_value}") if DEBUG
                return return_value
            end # roof_quadrant
            #------------------------------------------------------
            # eave & ridge are two deep arrays 
            def self.roof_quadrant(eave, ridge)
                center_line = self.gable_center_line(eave,ridge)
                mid_eave = center_line.first
                mid_ridge = center_line.last
                if (mid_ridge[0]<mid_eave[0]) && ((mid_ridge[1]-mid_eave[1]).abs < 0.001)
                    return_value = "Right"
                elsif (mid_ridge[0]>mid_eave[0]) && ((mid_ridge[1]-mid_eave[1]).abs < 0.001)
                    return_value = "Left"   
                elsif ((mid_ridge[0]-mid_eave[0]).abs < 0.001) && (mid_ridge[1]>mid_eave[1])
                    return_value = "Bottom"    
                elsif ((mid_ridge[0]-mid_eave[0]).abs <0.001) && (mid_ridge[1]<mid_eave[1])
                    return_value = "Top"
                elsif ((mid_ridge[0]<mid_eave[0]) && (mid_ridge[1]<mid_eave[1]))#
                    return_value = "NorthEast"
                elsif (mid_ridge[0]>mid_eave[0]) && (mid_ridge[1]<mid_eave[1])#
                    return_value = "NorthWest"
                elsif (mid_ridge[0]>mid_eave[0]) && (mid_ridge[1]>mid_eave[1])#
                    return_value = "SouthWest"
                elsif (mid_ridge[0]<mid_eave[0]) && (mid_ridge[1]>mid_eave[1])
                    return_value = "SouthEast"
                else
                    UI.message("ERROR MESSAGE#{self}:QUADRANT CALC DID NOT FIND A VALID QUADRANT")
                end # if

                puts("Quadrant: #{return_value}") if DEBUG
                return return_value
            end # roof_quadrant
            #------------------------------------------------------
            # returns the rotation angle to orient object parallel to ridge from vector [1,0,0]
            # based on quadrant of roof selected and relative angle to quadrant normal
            def self.beam_rotate_angle(quadrant,angle_in_degrees)

                case quadrant
                    when "NorthEast","SouthWest"
                        angle_in_degrees = 90-angle_in_degrees
                        angle_in_radians = angle_in_degrees*(Math::PI/180)                            
                    when "NorthWest","SouthEast"
                        angle_in_degrees = 90-angle_in_degrees
                        angle_in_radians = angle_in_degrees*(Math::PI/180)
                    when "Right","Left"
                        angle_in_degrees = 90
                        angle_in_radians = angle_in_degrees*(Math::PI/180)                            
                    when "Bottom","Top"
                        angle_in_degrees = 0
                        angle_in_radians = angle_in_degrees*(Math::PI/180)                            
                end # case

                #puts("Beam Rotation Angle: #{angle_in_degrees} - Radians:#{angle_in_radians}")
                return angle_in_degrees
            end # beam_rotate_angle
            #------------------------------------------------------
            # returns the an indication of which side of the ridge line
            # the rake is on
            def self.beam_side(beam_line,rake_point)
                closest_end_of_beam_line = rake_point.project_to_line(beam_line)
                furthest_end_of_beam_line = beam_line.first
                if furthest_end_of_beam_line == closest_end_of_beam_line
                    furthest_end_of_beam_line = beam_line.last
                end #if

                if closest_end_of_beam_line.x > furthest_end_of_beam_line.x
                    side = "Rake_Selected_Higher_X"
                elsif closest_end_of_beam_line.x < furthest_end_of_beam_line.x
                    side = "Rake_Selected_Lower_X"
                elsif closest_end_of_beam_line.y > furthest_end_of_beam_line.y
                    side = "Rake_Selected_Higher_Y"
                else
                    side = "Rake_Selected_Lower_Y"
                end # if
                puts("Found Side: #{side}") if DEBUG
                return side
            end # beam_side
            #------------------------------------------------------
            # returns the insertion point (Point3D) for the beam @ bottom left of new beam 
            # based on beam line, rake point, pitch, beam depth, beam width, beam height and
            def self.beam_insert_point(beam_line,rake_point,pitch,beam_depth,beam_width,beam_height,quadrant)
                side = SIP_tools.beam_side(beam_line,rake_point)

                closest_end_of_beam_line = rake_point.project_to_line(beam_line)
                furthest_end_of_beam_line = beam_line.first
                if furthest_end_of_beam_line == closest_end_of_beam_line
                    furthest_end_of_beam_line = beam_line.last
                end #if

                change_in_x = closest_end_of_beam_line.x - rake_point.x
                change_in_y = closest_end_of_beam_line.y - rake_point.y

                angle_in_radians = Math::atan(change_in_x/change_in_y)
                angle_in_degrees = angle_in_radians.radians

                x_offset = Math.sin(angle_in_radians)*(beam_width/2) # opposite
                y_offset = Math.cos(angle_in_radians)*(beam_width/2) # adjacent
                z_offset = SIP_tools.pitch_opposite(pitch,(beam_width/2))
                puts("X Offset: #{x_offset}") if DEBUG
                puts("Y Offset: #{y_offset}") if DEBUG
                puts("Z Offset: #{z_offset}") if DEBUG
                
                case quadrant
                    when "Bottom","Top"
                        case side
                            when "Rake_Selected_Higher_X"
                                insert_point = Geom::Point3d.new(furthest_end_of_beam_line) 
                                x_offset = x_offset
                                y_offset = -y_offset
                            when "Rake_Selected_Lower_X"
                                insert_point =  Geom::Point3d.new(closest_end_of_beam_line)
                                x_offset = x_offset
                                y_offset = -y_offset
                        end # case
                    when "Right","Left"
                        case side
                            when "Rake_Selected_Higher_Y"
                                insert_point = Geom::Point3d.new(furthest_end_of_beam_line)
                                x_offset = x_offset.abs
                                y_offset = y_offset
                            when "Rake_Selected_Lower_Y"
                                insert_point = Geom::Point3d.new(closest_end_of_beam_line)
                                x_offset = x_offset.abs
                                y_offset = y_offset
                        end # case
                    when "NorthWest","SouthEast"
                        case side
                            when "Rake_Selected_Higher_X"
                                insert_point = Geom::Point3d.new(furthest_end_of_beam_line)
                                x_offset = -x_offset
                                y_offset = -y_offset
                            when "Rake_Selected_Lower_X"
                                insert_point = Geom::Point3d.new(closest_end_of_beam_line)
                                x_offset = -x_offset
                                y_offset = -y_offset
                        end # case
                    when "NorthEast","SouthWest"
                        case side
                            when "Rake_Selected_Higher_X"
                                insert_point = Geom::Point3d.new(closest_end_of_beam_line)
                                x_offset = x_offset
                                y_offset = y_offset
                            when "Rake_Selected_Lower_X"
                                insert_point = Geom::Point3d.new(furthest_end_of_beam_line)
                                x_offset = x_offset
                                y_offset = y_offset
                        end # case
                end # case

                insert_point.x = insert_point.x+x_offset
                insert_point.y = insert_point.y+y_offset
                insert_point.z = insert_point.z-z_offset-beam_depth

                puts("Insertion point: #{insert_point.to_s}") if DEBUG
                return insert_point
            end # beam_insert_point
            #------------------------------------------------------
            # Returns a 2 position array with the x_offset @ poisiiton [0] and
            # the y_offset # position [1]
            def self.post_offset_on_beam(beam_line,rake_point,quadrant,move_by,angle_in_degrees)
                side = SIP_tools.beam_side(beam_line,rake_point)

                x_offset = move_by*Math.sin(angle_in_degrees.degrees) # opposite
                y_offset = move_by*Math.cos(angle_in_degrees.degrees) # adjacent

                case quadrant
                    when "Bottom","Top"
                        if side == "Rake_Selected_Lower_X"
                            x_offset = -x_offset
                            y_offset = -y_offset
                        else
                            x_offset = x_offset
                            y_offset = -y_offset
                        end # if
                    when "Right","Left"
                        x_offset = -x_offset
                        y_offset = y_offset
                    when "NorthWest","SouthEast"
                        x_offset = x_offset
                        y_offset = y_offset
                    when "NorthEast","SouthWest"
                        x_offset = x_offset
                        y_offset = y_offset
                end # case

                offset_values = [x_offset,y_offset]

                return offset_values
            end # post_position_on_beam
            #------------------------------------------------------
            # returns the rotation angle to orient object parallel to eave and ridge from vector [1,0,0]
            def self.roof_rotate_angle(eave, ridge)
                eave_pt1 = eave.first
                eave_pt2 = eave.last
                adjacent = self.x_distance_2pts(eave_pt1,eave_pt2)
                opposite = self.y_distance_2pts(eave_pt1,eave_pt2)
                angle_in_radians = Math::atan(opposite/adjacent)
                angle_in_degrees = angle_in_radians.radians
                case self.roof_quadrant(eave,ridge)
                    when "NorthEast"
                        angle_in_degrees = 180 - angle_in_degrees
                        angle_in_radians = angle_in_degrees*(Math::PI/180)                            
                    when "NorthWest"
                        angle_in_degrees = 180 + angle_in_degrees
                        angle_in_radians = angle_in_degrees*(Math::PI/180)
                    when "SouthWest"
                        angle_in_degrees = 360 - angle_in_degrees
                        angle_in_radians = angle_in_degrees*(Math::PI/180)
                    when "SouthEast"

                    when "Right"
                        
                    when "Left"
                        angle_in_degrees = angle_in_degrees + 180
                        angle_in_radians = angle_in_degrees*(Math::PI/180)
                    when "Bottom"
                        
                    when "Top"
                        angle_in_degrees = angle_in_degrees + 180
                        angle_in_radians = angle_in_degrees*(Math::PI/180)
                end # case

                #puts("Angle: #{angle_in_degrees}:Radians:#{angle_in_radians}")
                return angle_in_radians
            end # roof_rotate_angle
            #------------------------------------------------------
            def self.center_2pts(point1,point2)
                point1 = Geom::Point3d.new(point1)
                point2 = Geom::Point3d.new(point2)
                center = Geom.linear_combination(0.5,point1,0.5,point2)
            
                return center.to_a
            end # center_2pts
            #------------------------------------------------------
            def self.distance_2pts(point1,point2)
                point1 = Geom::Point3d.new(point1)
                point2 = Geom::Point3d.new(point2)
                distance = point1.distance(point2)
                return distance
            end # distance_2pts
            #------------------------------------------------------
            def self.x_distance_2pts(point1,point2)
                distance = point2[0] - point1[0]
                return distance.abs
            end # x_distance_2pts
            #------------------------------------------------------
            def self.y_distance_2pts(point1,point2)
                distance = point2[1] - point1[1]
                return distance.abs
            end # y_distance_2pts
            #------------------------------------------------------
            def self.z_distance_2pts(point1,point2)
                distance = point2[2] - point1[2]
                return distance.abs
            end # z_distance_2pts
            #------------------------------------------------------
            def self.radians_from_pitch(pitch)
                tan_angle = pitch/12.0
                radians =  Math.atan(tan_angle)
                return radians
            end # radians_from_pitch
            #------------------------------------------------------
            def self.mid_point?(mid_point,point1,point2)
                mid_point = Geom::Point3d.new(mid_point)
                point1 = Geom::Point3d.new(point1)
                point2 = Geom::Point3d.new(point2)

                if mid_point.on_line?([point1,point2])
                    distance1 = mid_point.distance(point1)
                    distance2 = mid_point.distance(point2)
                    distance3 = point1.distance(point2)
                    if distance1 < distance3 && distance2 < distance3
                        return true
                    else
                        return false
                    end # if
                else
                    return false
                end # if                    
            end # mid_point?
            #------------------------------------------------------
            def self.corners(selection)
                corners = []
                point_count = 0  
                    if selection.is_a?(Sketchup::Face)
                        #UI.messagebox("Found a Face")
                        selection.outer_loop.vertices.each {|point|
                            corners[point_count] = point.position.to_a
                            #puts("Point[#{point_count}]: #{corners[point_count]}")
                            point_count +=1
                        } # each
                    end # if
                corner_count = 0
                return_count = 0
                return_value = []
                while corner_count < corners.count
                    if corner_count == 0
                        prior_count = (corners.count-1)
                    else
                        prior_count = corner_count - 1
                    end # if
                    if corner_count == (corners.count - 1)
                        next_count = 0
                    else
                        next_count = (corner_count + 1)
                    end # if
                    if !(SIP_tools.mid_point?(corners[corner_count],corners[prior_count],corners[next_count]))
                        return_value[return_count] = corners[corner_count]
                        return_count += 1
                    end # if
                    corner_count += 1
                end # while
                return return_value
            end # corners
            #------------------------------------------------------
            def self.precision(points,ndigits)
                points.each {|point|
                    point[0] = point[0].round(ndigits)
                    point[1] = point[1].round(ndigits)
                    point[2] = point[2].round(ndigits)            
                }
            end # precision
            #------------------------------------------------------
            # array is sorted by indexes at *indx_order in that order
            def self.sort_by_index(array, reverse, *idx_order)
                return_value = array.sort_by { |a| a.values_at(*idx_order)}
                if reverse
                    return_value.reverse!
                end # if
                return return_value
            end # sort_by_index
            #------------------------------------------------------
            def self.min_points(points,quadrant)
                self.precision(points,10)
                points.uniq!
                points = self.sort_by_index(points,false,2)
                min_z_pt = points.first
                points = points.select {|point| point[2] == min_z_pt[2]}
                case quadrant
                    when "NorthEast"
                        points = self.sort_by_index(points,false,0)#
                    when "NorthWest"
                        points = self.sort_by_index(points,false,0)#
                    when "SouthWest"
                        points = self.sort_by_index(points,false,0)#
                    when "SouthEast"
                        points = self.sort_by_index(points,false,0)#
                    when "Right"
                        points = self.sort_by_index(points,false,0)#
                    when "Left"
                        points = self.sort_by_index(points,true,0)#
                    when "Bottom"
                        points = self.sort_by_index(points,false,0)#
                    when "Top"
                        points = self.sort_by_index(points,false,0)#
                    else
                        points = self.sort_by_index(points,false,0)#
                end
                return points
            end # min_points
            #------------------------------------------------------
            def self.max_points(points,quadrant)
                self.precision(points,10)
                points.uniq!
                points = self.sort_by_index(points,false,2)
                max_z_pt = points.last
                points = points.select {|point| point[2] == max_z_pt[2]}
                case quadrant
                    when "NorthEast"
                        points = self.sort_by_index(points,false,0)#
                    when "NorthWest"
                        points = self.sort_by_index(points,false,0)#
                    when "SouthWest"
                        points = self.sort_by_index(points,false,0)#
                    when "SouthEast"
                        points = self.sort_by_index(points,false,0)#
                    when "Right"
                        points = self.sort_by_index(points,false,0)#
                    when "Left"
                        points = self.sort_by_index(points,true,0)#
                    when "Bottom"
                        points = self.sort_by_index(points,false,0)#
                    when "Top"
                        points = self.sort_by_index(points,false,0)
                    else
                        points = self.sort_by_index(points,false,0)
                end
                return points
            end # max_points
            #------------------------------------------------------
            def self.pitch(eave,ridge)
                pitch = nil
                pitch_line = SIP_tools.gable_center_line(eave, ridge)
                
                start = pitch_line.first
                finish = pitch_line.last
                x_length = SIP_tools.x_distance_2pts(start,finish)
                y_length = SIP_tools.y_distance_2pts(start,finish)
                rise = SIP_tools.z_distance_2pts(start,finish)
                run = Math::hypot(x_length,y_length)
                pitch = (rise/run)*12.0
                return pitch.abs
            end # pitch
            #------------------------------------------------------
            def self.get_line_segement(selections)
                UI.messagebox("#{self}.0")
                segment_count = 0
                edge_count = 0
                x_pts = []
                y_pts = []
                z_pts = []
                while segment_count < selections.count
                    wall_edge = selections[segment_count]
                    if (wall_edge.is_a?(Sketchup::Edge))
                        if (edge_count > 0) && (z_pts[0] ==  wall_edge.start.position.z)
                            x_pts[edge_count] = wall_edge.start.position.x
                            y_pts[edge_count] = wall_edge.start.position.y
                            z_pts[edge_count] = wall_edge.start.position.z
                            edge_count +=1
                            x_pts[edge_count] = wall_edge.end.position.x
                            y_pts[edge_count] = wall_edge.end.position.y
                            z_pts[edge_count] = wall_edge.start.position.z
                            edge_count +=1
                        elsif edge_count == 0
                            x_pts[edge_count] = wall_edge.start.position.x
                            y_pts[edge_count] = wall_edge.start.position.y
                            z_pts[edge_count] = wall_edge.start.position.z
                            edge_count +=1
                            x_pts[edge_count] = wall_edge.end.position.x
                            y_pts[edge_count] = wall_edge.end.position.y
                            z_pts[edge_count] = wall_edge.start.position.z
                            edge_count +=1
                        end # if
                    end # if
                    segment_count +=1
                end # while
                segment_count =0
                x_pts.sort!
                y_pts.sort!
                z_pts.sort!
                if x_pts[0] == x_pts[1]
                    start_pt = [x_pts.first,y_pts.first,z_pts.first]
                    end_pt = [x_pts.first,y_pts.last,z_pts.first]
                else
                    start_pt = [x_pts.first,y_pts.first,z_pts.first]
                    end_pt = [x_pts.last,y_pts.first,z_pts.first]
                end # if
                entities = model.active_entities
                wall_edge = entities.add_line start_pt,end_pt
                return wall_edge
            end # get_line_segement
            #------------------------------------------------------
            def self.points(where,wall_line)
                wall_edge = []
                wall_edge[0] = wall_line[0].to_a
                wall_edge[1] = wall_line[1].to_a
                case where
                    when "Top"
                        wall_edge = self.sort_by_index(wall_edge,true,0)
                    when "Bottom"
                        wall_edge = self.sort_by_index(wall_edge,false,0)
                    when "Right"
                        wall_edge = self.sort_by_index(wall_edge,false,1)
                    when "Left"
                        wall_edge = self.sort_by_index(wall_edge,true,1)
                    when "SouthEast","NorthEast"
                        wall_edge = self.sort_by_index(wall_edge,false,1)
                    when "SouthWest","NorthWest"
                        wall_edge = self.sort_by_index(wall_edge,true,1)
                end # case
                wall_line = []
                wall_line[0] = self.array_to_point(wall_edge[0])
                wall_line[1] = self.array_to_point(wall_edge[1])

                return wall_line
            end # points
            #------------------------------------------------------
            def self.panels_in(numerator,denominator)
                array = numerator.divmod(denominator)
                return array
            end # panels_in    
            #------------------------------------------------------
            def self.add_layer(layer)
                model = Sketchup.active_model
                layers = model.layers
                layer = layers.add(layer)
                return layer
            end # add_layer
            #------------------------------------------------------
            def self.get_selection
                model = Sketchup.active_model
                selections = model.selection
                if selections.nil?
                    UI.messagebox("ERROR MESSAGE: NO SELECTION - PLEASE SELECT AN OBJECT AND TRY AGAIN")
                    return nil
                else
                    return selections
                end # if
            end # get_selection
            #------------------------------------------------------
            def self.get_first_selection
                model = Sketchup.active_model
                selections = model.selection
                if selections.nil?
                    UI.messagebox("ERROR MESSAGE: NO SELECTION - PLEASE SELECT AN OBJECT AND TRY AGAIN")
                    return nil
                else
                    return selections.first
                end # if
            end # get_first_selection
            #------------------------------------------------------
            def self.start_undo(description,hide_steps)
                Sketchup.active_model.start_operation(description, hide_steps)
            end # start_undo
            #------------------------------------------------------
            def self.stop_undo
                Sketchup.active_model.commit_operation
            end # stop_undo
            #------------------------------------------------------
            # returns a line (array of two Point3Ds) where wall should be placed
            def self.angle_to_orient_wall_to_house(orientation,wall_line)
                points = []#SIP_tools.edge_to_point_array(wall_line)
                points[0] = wall_line[0].to_a
                points[1] = wall_line[1].to_a
                case orientation
                    when "Bottom"
                        angle_in_degrees = 0
                    when "Right"
                        angle_in_degrees = 90
                    when "Top"
                        angle_in_degrees = 180
                    when "Left"
                        angle_in_degrees = 270
                    when "SouthEast"
                        adjacent = SIP_tools.x_distance_2pts(points.first,points.last)
                        opposite = SIP_tools.y_distance_2pts(points.first,points.last)
                        angle_in_radians = Math.atan(opposite/adjacent)
                        angle_in_degrees = angle_in_radians.radians
                    when "NorthEast"
                        adjacent = SIP_tools.x_distance_2pts(points.first,points.last)
                        opposite = SIP_tools.y_distance_2pts(points.first,points.last)
                        angle_in_radians = Math.atan(opposite/adjacent)
                        angle_in_degrees = (90-angle_in_radians.radians)+90
                    when "NorthWest"
                        adjacent = SIP_tools.x_distance_2pts(points.first,points.last)
                        opposite = SIP_tools.y_distance_2pts(points.first,points.last)
                        angle_in_radians = Math.atan(opposite/adjacent)
                        angle_in_degrees = angle_in_radians.radians+180
                    when "SouthWest"
                        adjacent = SIP_tools.x_distance_2pts(points.first,points.last)
                        opposite = SIP_tools.y_distance_2pts(points.first,points.last)
                        angle_in_radians = Math.atan(opposite/adjacent)
                        angle_in_degrees = (90 - angle_in_radians.radians)+270
                end # case
                #puts("Angle to orient wall: #{angle_in_degrees}")
                return angle_in_degrees
            end #angle_to_orient_wall_to_house
            #------------------------------------------------------
            # returns an angle in degrees to rotate floor
            def self.angle_to_orient_floor_to_house(corners)
                adjacent = SIP_tools.x_distance_2pts(corners[0],corners[1])
                hypot = SIP_tools.distance_2pts(corners[0],corners[1])
                angle_in_radians = Math.acos(adjacent/hypot)
                angle_in_degrees = angle_in_radians.radians-90
                puts("Rotate Floor: #{angle_in_degrees}") if DEBUG

                return angle_in_degrees
            end #angle_to_orient_wall_to_house
            #------------------------------------------------------
            # returns a line (array of two Point3Ds) where beam should be placed
            def self.beam_line_selection(selections)
                # manage possible multiple edge selections
                horizontal_edges = []
                edge_count = 0
                beam_level = -1000.0
                selections.each {|edge|
                    if edge.start.position.z > beam_level
                        beam_level = edge.start.position.z
                    end # if
                    if edge.end.position.z > beam_level
                        beam_level = edge.end.position.z
                    end # if
                }
                #puts("Beam level: #{beam_level}")
                selections.each {|edge| 
                    if((edge.start.position.z == beam_level) && (edge.end.position.z == beam_level))
                        horizontal_edges[edge_count] = edge
                        edge_count += 1
                    end # if
                } # each
                #puts("Horizontal Edges:")
                horizontal_edges.each {|edge|
                    #puts("Start: #{edge.start.position} End: #{edge.end.position}")
                }
                if (horizontal_edges.count == 1) && (horizontal_edges[0].is_a?(Sketchup::Edge))
                    beam_edge = horizontal_edges[0]
                    beam_line = []
                    beam_line[0] = beam_edge.start.position
                    beam_line[1] = beam_edge.end.position    
                    #puts("Single Beam Edge:")
                    #puts("Start: #{beam_line[0]}")
                    #puts("End: #{beam_line[1]}")
                elsif
                    # find point closest to origin on edge
                    edge = horizontal_edges[0]
                    closest = edge.start.position
                    horizontal_edges.each {|edge| 
                        if closest < edge.start.position
                            closest = edge.start.position
                        end #if
                        if closest < edge.end.position
                                closest = edge.end.position
                        end # if
                    } # each
                    # find point furthest from origin on edge
                    edge = horizontal_edges[0]
                    furthest = edge.start.position
                    horizontal_edges.each {|edge| 
                        if edge.start.position < furthest
                            furthest = edge.start.position
                        end #if
                        if edge.end.position < furthest
                                furthest = edge.end.position
                        end # if
                    } # each
                    # create wall_line
                    beam_line = []
                    beam_line[0] = closest
                    beam_line[1] = furthest
                    #puts("Result of Mutiple Wall Edges Selected:")
                    #puts("Start: #{beam_line[0]}")
                    #puts("End: #{beam_line[1]}")
                else
                    puts("LOST#{self}")
                    beam_line = nil
                end # if
                
                return beam_line
            end # beam_line_selection
            #------------------------------------------------------
            def self.wall_line_selection(selections)
                # manage possible multiple edge selections
                horizontal_edges = []
                edge_count = 0
                floor_level = 1000.0
                selections.each {|edge|
                    if edge.start.position.z < floor_level
                        floor_level = edge.start.position.z
                    end # if
                    if edge.end.position.z < floor_level
                        floor_level = edge.end.position.z
                    end # if
                }
                #puts("Floor level: #{floor_level}")
                selections.each {|edge| 
                    if((edge.start.position.z == floor_level) && (edge.end.position.z == floor_level))
                        horizontal_edges[edge_count] = edge
                        edge_count += 1
                    end # if
                } # each
                #puts("Horizontal Edges:")
                horizontal_edges.each {|edge|
                    # puts("Start: #{edge.start.position} End: #{edge.end.position}")
                }
                if (horizontal_edges.count == 1) && (horizontal_edges[0].is_a?(Sketchup::Edge))
                    wall_edge = horizontal_edges[0]
                    wall_line = []
                    wall_line[0] = wall_edge.start.position
                    wall_line[1] = wall_edge.end.position    
                    #puts("Single Wall Edge:")
                    #puts("Start: #{wall_line[0]}")
                    #puts("End: #{wall_line[1]}")
                elsif
                    # find point closest to orgin on edge
                    edge = horizontal_edges[0]
                    closest = edge.start.position
                    horizontal_edges.each {|edge| 
                        if closest < edge.start.position
                            closest = edge.start.position
                        end #if
                        if closest < edge.end.position
                                closest = edge.end.position
                        end # if
                    } # each
                    # find point furthest from origin on edge
                    edge = horizontal_edges[0]
                    furthest = edge.start.position
                    horizontal_edges.each {|edge| 
                        if edge.start.position < furthest
                            furthest = edge.start.position
                        end #if
                        if edge.end.position < furthest
                                furthest = edge.end.position
                        end # if
                    } # each
                    # create wall_line
                    wall_line = []
                    wall_line[0] = closest
                    wall_line[1] = furthest
                    #puts("Result of Mutiple Wall Edges Selected:")
                    #puts("Start: #{wall_line[0]}")
                    #puts("End: #{wall_line[1]}")
                else
                    puts("LOST#{self}")
                    wall_line = nil
                end # if
                
                return wall_line
            end # wall_line_selection
            #------------------------------------------------------
            # returns a Point3D that is the lowest in a selection
            def self.lowest_selected_point(selections)
                found_edges = selections.select {|entity| entity.is_a?(Sketchup::Edge)}
                found_points = []
                count = 0
                found_edges.each {|edge|
                    found_points[count] = edge.start.position
                    found_points[count+1] = edge.end.position
                    count = count + 2
                } # each
                first_point = found_points.first
                lowest = first_point.z
                lowest_index = 0
                count = 0
                found_points.each {|point|
                    if point.z < lowest
                        lowest = point.z
                        lowest_index = count
                    end #if
                    count += 1
                } # each

                return found_points[lowest_index]
            end # lowest_selected_point
            #------------------------------------------------------
            def self.find_selected_pitch(selections,beam_line)
                found_edges = selections.select {|entity| entity.is_a?(Sketchup::Edge)}
                found_points = []
                count = 0
                found_edges.each {|edge|
                    found_points[count] = edge.start.position
                    found_points[count+1] = edge.end.position
                    count = count + 2
                } # each
                first_point = found_points.first
                highest = first_point.z
                lowest = first_point.z
                lowest_index = 0
                highest_index = 0
                count = 0
                found_points.each {|point|
                    if point.z > highest
                        highest = point.z
                        highest_index = count
                    end #if
                    if point.z < lowest
                        lowest = point.z
                        lowest_index = count
                    end #if
                    count += 1
                } # each
                rise = highest-lowest
                if rise == 0
                    pitch = nil
                else
                    closest_end_of_beam_line = found_points[lowest_index].project_to_line(beam_line)
                    pitch_hypot = found_points[lowest_index].distance(closest_end_of_beam_line)
                    pitch_hypot_sq = pitch_hypot**2
                    rise_sq = rise**2
                    run = Math.sqrt((pitch_hypot_sq-rise_sq))
                    pitch = rise/run*12
                    puts("Pitch of selected Roof: #{pitch}") if DEBUG
                end # if
                return pitch
            end # find_selected_pitch
            #------------------------------------------------------
            def self.find_selected_height(selections)
                found_edges = selections.select {|entity| entity.is_a?(Sketchup::Edge)}
                first_edge = found_edges.first
                highest = first_edge.start.position.z
                lowest = first_edge.start.position.z
                found_edges.each {|entity|
                    if entity.start.position.z > highest
                        highest = entity.start.position.z
                    end #if
                    if entity.end.position.z > highest
                            highest = entity.end.position.z
                    end # if
                    if entity.start.position.z < lowest
                        lowest = entity.start.position.z
                    end #if
                    if entity.end.position.z < lowest
                            lowest = entity.end.position.z
                    end # if
                } # each
                height = highest-lowest
                if height == 0
                    height = nil
                end # if
                return height
            end # find_selected_height
            #------------------------------------------------------
            def self.place_and_orient_floor(floor)
                # place, tilt and rotate roof at insertion point
                floor_component = floor.object
                corner_points = floor.corners

                # place floor
                insertion_point = Geom::Point3d.new(corner_points[0])
                puts("Floor Insertion point: #{insertion_point}") if DEBUG
                move_transformation = Geom::Transformation.new(insertion_point)
                floor_component.move! move_transformation

                # align with floor
                
                vector = Geom::Vector3d.new(0,0,1)
                angle_in_radians = (SIP_tools.angle_to_orient_floor_to_house(corner_points)).degrees
                puts("Floor Rotation angle: #{angle_in_radians.radians}") if DEBUG
                rotation_transformation = Geom::Transformation.rotation(insertion_point, vector,angle_in_radians) 
                floor_component.transform! rotation_transformation
            end # place_and_orient_floor
            #------------------------------------------------------
            def self.place_tilt_and_orient_roof(roof)
                # place, tilt and rotate roof at insertion point
                roof_component = roof.object
                pitch_in_radians = SIP_tools.radians_from_pitch(roof.pitch)

                # place roof
                insertion_point = Geom::Point3d.new(roof.eave.first)
                #puts("Roof Insertion point: #{insertion_point}")
                move_transformation = Geom::Transformation.new(insertion_point)
                roof_component.move! move_transformation

                # adjust for pitch
                vector = Geom::Vector3d.new(1,0,0)
                rotation_transformation = Geom::Transformation.rotation(insertion_point, vector, pitch_in_radians)
                roof_component.transform! rotation_transformation

                # align with wall
                vector = Geom::Vector3d.new(0,0,1)
                angle_in_radians = SIP_tools.roof_rotate_angle(roof.eave,roof.ridge)
                #puts("Roof Rotation angle: #{angle_in_radians.radians}")
                rotation_transformation = Geom::Transformation.rotation(insertion_point, vector,angle_in_radians) 
                roof_component.transform! rotation_transformation
            end # place_tilt_and_orient_roof
            #------------------------------------------------------
            def self.place_and_orient_wall(wall,wall_line,side_of_house)
                # place and rotate wall at insertion point
                wall_component = wall.object

                # place wall 
                wall_line = SIP_tools.points(side_of_house,wall_line)
                insertion_point = wall_line[0]
                move_transformation = Geom::Transformation.new(insertion_point)
                wall_component.move! move_transformation

                # align with house
                vector = Geom::Vector3d.new(0, 0, 1)
                angle_in_degrees = SIP_tools.angle_to_orient_wall_to_house(side_of_house,wall_line)                        
                angle_in_radians = angle_in_degrees.degrees
                rotation_transformation = Geom::Transformation.rotation(insertion_point, vector, angle_in_radians)
                wall_component.transform! rotation_transformation
                return wall              
            end # place_and_orient_wall
            #------------------------------------------------------
            def self.closets_two_points(face1,face2)#,trans)
                face1_points = face1.outer_loop.vertices
                face1_point_count = 0
                face1_start_points = []
                face1_points.each {|point| 
                    face1_start_points[face1_point_count] = point.position#.transform trans
                    face1_point_count += 1
                } # each
                face2_points = face2.outer_loop.vertices
                face2_point_count = 0
                face2_start_points = []
                face2_points.each {|point| 
                    face2_start_points[face2_point_count] = point.position#.transform trans
                    face2_point_count += 1
                } # each
                face_count = 0
                find_count = 0
                first_pair = []
                second_pair = []
                distance1 = 9999999999
                face1_start_points.each {|face1_point|
                    face2_start_points.each {|face2_point|
                        if distance1 > face1_point.distance(face2_point)
                            #puts("NEW MIN @ [#{face_count},#{find_count}]##############################")
                            distance1 = face1_point.distance(face2_point)
                            first_pair = [face_count,find_count]
                        end # if
                        find_count += 1
                    } # each
                    find_count = 0
                    face_count += 1
                } # each
                distance2 = 9999999999
                face_count = 0
                find_count = 0
                face1_start_points.each {|face1_point|
                    face2_start_points.each {|face2_point|
                        if !((face_count == first_pair[0]) && (find_count == first_pair[1]))
                            if distance2 > face1_point.distance(face2_point)
                                #puts("NEW MIN @ [#{face_count},#{find_count}]##############################")
                                distance2 = face1_point.distance(face2_point)
                                second_pair = [face_count,find_count]
                            end # if
                        end # if
                        find_count += 1
                    } # each
                    find_count = 0
                    face_count += 1
                } # each

                #puts("First Pair found #{first_pair[0]},#{first_pair[1]}")
                #puts("Second Pair found #{second_pair[0]},#{second_pair[1]}")
                return [first_pair,second_pair]

            end #closets_two_points
            #------------------------------------------------------
            def self.highest_x?(face)
                points = face.outer_loop.vertices
                max = 0.0
                points.each {|point|
                    if point.position.x > max
                        max = point.position.x
                    end # if
                }
                return max
            end # highest_x?
            #------------------------------------------------------
            def self.connection_face(closest,face1,face2)#,trans)
                first_pair = closest[0]
                second_pair = closest[1]
                face1_points = face1.outer_loop.vertices
                face1_point_count = 0
                face1_start_points = []
                face1_points.each {|point| 
                    face1_start_points[face1_point_count] = point.position#.transform trans
                    face1_point_count += 1
                } # each
                face2_points = face2.outer_loop.vertices
                face2_point_count = 0
                face2_start_points = []
                face2_points.each {|point| 
                    face2_start_points[face2_point_count] = point.position#.transform trans
                    face2_point_count += 1
                } # each
                union_points = [face1_start_points[first_pair[0]],face2_start_points[first_pair[1]],face2_start_points[second_pair[1]],face1_start_points[second_pair[0]]]
                union_points.uniq!
                #puts("Number of connection points: #{union_points.count}")
                #puts("Connection Outline:")
                #union_points.each {|point|puts("      Adding a point to the mesh: #{point}")}

                return union_points
            end # connection_face
            #------------------------------------------------------
            def self.is_a_window_or_door_face?(entity)
                if entity.is_a?(Sketchup::Face)
                    if (entity.get_attribute(SIP_DICTIONARY,TYPE)=="window side") ||  (entity.get_attribute(SIP_DICTIONARY,TYPE)=="door side")
                        puts("Found a window or door side") if DEBUG
                        return true
                    else
                        return false
                    end # if
                else
                    return false
                end # if
            end # is_a_window_or_door_face?
            #------------------------------------------------------
            # returns the opposite length given a pitch and an adjacent length
            def self.pitch_opposite(pitch,length)
                hypot = SIP_tools.pitch_hypot(pitch,length)
                hypot_sq = hypot**2
                length_sq = length**2
                opposite = Math.sqrt(hypot_sq-length_sq)
                
                return opposite
            end # pitch_opposite
            #------------------------------------------------------
            # returns the hypot length given a pitch and an adjacent length
            def self.pitch_hypot(pitch,length)
                puts("Pitch: #{pitch}") if DEBUG
                puts("Length: #{length}") if DEBUG
                pitch_hypot = (Math::hypot(12,pitch)/12) * length

                return pitch_hypot                    
            end # eave_overhang_hypot
            #------------------------------------------------------
            # returns the plumb angle in radians given a pitch
            def self.pitch_plumb_angle(pitch)
                plumb_angle_in_radians = Math.atan(pitch/12)
                
                return plumb_angle_in_radians
            end # pitch_plumb_angle
            #------------------------------------------------------
            # returns the opposite length given an angle and an adjacent length
            def self.angle_adjacent_to_opposite(angle_in_degrees,adjacent)
                opposite = Math.tan(angle_in_degrees.degrees)*adjacent
                
                return opposite
            end # angle_adjacent_to_opposite
            #------------------------------------------------------
            def self.eave_rake_extention(angle_point,hypot_point,adj_point,pitch,eave_overhang)
                hypot_length = SIP_tools.distance_2pts(angle_point,hypot_point)
                adjacent_length = SIP_tools.distance_2pts(angle_point,adj_point)
                overhang_angle_in_radians = Math.acos(adjacent_length/hypot_length)
                overhang_angle_in_degrees = 90-overhang_angle_in_radians.radians
                #puts("Overhang Angle: #{overhang_angle_in_degrees}")
                opposite_length = Math.tan(overhang_angle_in_degrees.degrees)*self.pitch_hypot(pitch,eave_overhang)

                return opposite_length
            end # eave_rake_extention
            #------------------------------------------------------
            def self.roundup(number,decimals)
                #puts("Decimals: #{decimals}")
                if decimals < 0 
                    #puts("<")
                    divisor = 10**decimals.abs
                elsif decimals == 0
                    #puts("=")
                    divisor = 1.0
                elsif decimals > 0
                    power = 10**decimals
                    #puts(">#{power}")
                    divisor = 1.0/power
                end # if
                #puts("Divisor: #{divisor}")
                #puts("Number: #{number}")
                result = number.divmod(divisor)
                #puts("Quotient: #{result[0]}")
                #result[0] = result[0]*divisor
                #puts("Adjusted: #{result[0]}")
                if result[1]>0
                    result[0] += divisor
                end # if
                #puts("Mod: #{result[1]}")
                #puts("Return: #{result[0]}")
                return_value = result[0]

                return return_value
            end # roundup
            #------------------------------------------------------
            # methods below are copied from external sources and are
            # not implemented yet
            #------------------------------------------------------
            def self.group_by_walls(faces)
                result = []
                queue = faces
                
                # Uses a queue to remove utilized faces
                until queue.empty?
                    curr = queue.pop
                    same = get_connected_faces_on_plane(curr)
                    result << Wall.new(same)
                    queue -= same
                end
                result
            end # group_by_walls
            #------------------------------------------------------
            # Return list of connected faces that have the same plane
            def self.get_connected_faces_on_plane(face)
                result = {}
                queue = [face]
                until queue.empty?
                    curr = queue.pop
                    next if result.key? curr
                    result[curr] = curr
                    same = get_connected_faces(curr).select { |x| same_plane?(curr, x) }
                    same.each do |f|
                    queue << f
                    end
                end
                result.keys
            end # get_connected_faces_on_plane
            #------------------------------------------------------
            # Return list of faces that share the same edges
            def self.get_connected_faces(face)
                edges = face.loops.map(&:edges).flatten.uniq
                edges.map(&:faces).flatten.uniq - [face]
            end # get_connected_faces
            #------------------------------------------------------
            # True if a and b share the same plane
            def self.same_plane?(a, b)
                a.plane[1..-1].zip(b.plane[1..-1]).select do |x, y|
                (x - y).abs > 0.001
                end.empty?
            end # same_plane         
            #------------------------------------------------------
            def self.print_transformation(transformation)
                label_num = 0
                label = ["X: ","Y: ","Z: ","Origin: "]
                str4x4 = transformation.to_a.each_slice(4).inject("") { |str, row| 
                    i = 1
                    new = []
                    new[0] = label[label_num]
                    label_num = label_num + 1
                    row.each { |corrected|
                        new[i] = corrected.round(5)
                        i = i + 1
                    }
                    "#{str}\r\n#{new}" 
                }
                puts("Transformation:")  if DEBUG
                puts("#{str4x4}") if DEBUG

            end # print_transformation
            #------------------------------------------------------
            def self.feet_output(length)
                        #puts("length: #{length} height: #{(length/12)} floor:#{(length/12).floor} inches: #{SIP_tools.roundup(((length/12)-(length/12).floor)*12,0)}")
                        ("#{(length/12).floor}' #{SIP_tools.roundup(((length/12)-(length/12).floor)*12,0)}''").to_s
            end # feet

        end # SIP_tools
    end # SIP_structures
end # TLH_Structures_LLC






