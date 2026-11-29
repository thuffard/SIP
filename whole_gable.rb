module TLH_Structures_LLC
    module SIP_structures
        # SIP_whole_gable: a whole gable end wall built as ONE SIP wall, both rakes in one piece, so the apex is a
        # panel joint only when the panel layout puts one there (residential: ridge post under the apex) and can
        # be the middle of a panel (trussed work, no post).
        #
        # Built by SIP_builder.draw_gable_wall_from_face (a selected face, menu "Add SIP Whole Gable Wall") or
        # SIP_builder.draw_whole_gable_wall (corner points, for scripts). See the comment block on those two
        # methods in SIP_builder.rb for the arguments.
        #
        # The wall is drawn in its own coordinates and then placed: x along the wall, left to right as seen
        # from outside; y into the building (exterior skin at y = 0, interior skin at y = thickness); z up from
        # the bottom of the wall. Same conventions as SIP_gable: SIP panels the full thickness, a bottom plate,
        # top plates along the rakes (one per rake, mitred at the apex), an end cap at each end without a post,
        # block splines at the panel joints, vertical chases in each panel and the two horizontal chases.
        class SIP_whole_gable < SIP_object
            attr_reader :wall_width, :top_line, :wall_thickness, :spans, :warnings
            MIN_SHOULDER = 4.0 # inches: end caps need room under the top plate
            #------------------------------------------------------
            def post_initialize(opts)
                super(opts)
                @wall_width = opts[:wall_width]
                @top_line = opts[:top_line]
                @warnings = []
                @spans = []
            end # post_initialize
            #------------------------------------------------------
            def default_layer
                "2 - Building Element - Walls"
            end # default_layer
            #------------------------------------------------------
            def default_definition
                "Wall"
            end # default_definition
            #------------------------------------------------------
            def default_type
                "Gable Wall" # the takeoff counts walls by this name
            end # default_type
            #------------------------------------------------------
            def geometry
                SIP_gable_geometry
            end # geometry
            #------------------------------------------------------
            # exterior outline [u, z]: bottom left, bottom right, then the top line from right to left
            def outline
                [[0.0, 0.0], [wall_width, 0.0]] + top_line.reverse
            end # outline
            #------------------------------------------------------
            # underside of the top plates
            def plate_line
                @plate_line ||= geometry.offset_down(top_line, TWO_BY_THICKNESS)
            end # plate_line
            #------------------------------------------------------
            def apex
                top_line.max_by { |p| p[1] }
            end # apex
            #------------------------------------------------------
            def add_faces(thickness)
                @wall_thickness = thickness
                ol = outline
                n = ol.size
                ext = ol.map { |u, z| [u, 0, z] }
                int = ol.map { |u, z| [u, thickness, z] }
                draw_face(ext, "exterior", exterior_layer, "ex_wall")
                draw_face(int, "interior", interior_layer, "in_wall")
                n.times { |i|
                    j = (i + 1) % n
                    side = if i == 0 then "bottom"
                           elsif i == 1 then "right side"
                           elsif i == n - 1 then "left side"
                           else "top"
                           end
                    draw_face([ext[i], ext[j], int[j], int[i]], side, "1 - Walls - Sides", "side_wall")
                }
            end # add_faces
            #------------------------------------------------------
            # 2D [u, z] outline -> lumber let into the foam between the skins
            def add_lumber(name, pts)
                SIP_builder.insert_object_with_points(SIP_2x, name, pts.map { |u, z| [u, 0, z] },
                    wall_thickness - 2 * SKIN_THICKNESS, 0, SKIN_THICKNESS, 0, 0, entities_in_object)
            end # add_lumber
            #------------------------------------------------------
            def add_bottom_plate!
                add_lumber("Bottom Plate", [[0, 0], [wall_width, 0], [wall_width, TWO_BY_THICKNESS], [0, TWO_BY_THICKNESS]])
            end # add_bottom_plate!
            #------------------------------------------------------
            # one plate per sloped edge, mitred where they meet, cut plumb at the wall ends
            def add_top_plates!
                inner = plate_line
                top_line.each_cons(2).with_index { |(a, b), k|
                    add_lumber("Gable Top Plate", [a, b, inner[k + 1], inner[k]])
                }
            end # add_top_plates!
            #------------------------------------------------------
            # between the bottom plate and the underside of the top plate
            def add_end_cap_left!
                add_lumber("End Cap", geometry.region(plate_line, 0.0, TWO_BY_THICKNESS, TWO_BY_THICKNESS))
            end # add_end_cap_left!
            #------------------------------------------------------
            def add_end_cap_right!
                add_lumber("End Cap", geometry.region(plate_line, wall_width - TWO_BY_THICKNESS, wall_width, TWO_BY_THICKNESS))
            end # add_end_cap_right!
            #------------------------------------------------------
            # panel_width "4ft" or "8ft"; layout as seen from outside: "Left", "Right", "Joint at apex", "Centred on apex"
            def fill_with_panels!(panel_width, layout)
                if panel_width.to_s == "4ft"
                    width = FOUR_FOOT_PANEL
                    chase_offsets = [CHASE_V1_OFFSET]
                else
                    width = EIGHT_FOOT_PANEL
                    chase_offsets = [CHASE_V1_OFFSET, CHASE_V2_OFFSET]
                end # if
                @spans, found = geometry.panel_spans(wall_width, apex[0], layout, width, GAP, FRACTIONAL_MIN * 12)
                @warnings.concat(found)
                t = wall_thickness

                @spans.each { |a, b|
                    pts = geometry.region(top_line, a, b, 0.0).map { |u, z| [u, 0, z] }
                    SIP_builder.insert_object_with_points(SIP_panel, "SIP", pts, t, 0, 0, 0, 0, entities_in_object)

                    # vertical chases: 2' (and 6') in from the panel's left edge in a full panel, the middle of a part panel
                    offsets = (b - a) >= width - SIP_gable_geometry::TOL ? chase_offsets : [(b - a) / 2.0]
                    offsets.each { |off|
                        u = a + off
                        center = Geom::Point3d.new(u, t / 2, 0)
                        SIP_echase.new(center: center, family: entities_in_object, length: -geometry.z_at(top_line, u), orientation: VERTICAL, type: "Vertical Chase")
                    }
                }

                # block splines at the joints, from the bottom plate up to the underside of the top plate
                geometry.joints(@spans, GAP).each { |c|
                    pts = geometry.region(plate_line, c - BS_THICKNESS / 2, c + BS_THICKNESS / 2, TWO_BY_THICKNESS).map { |u, z| [u, 0, z] }
                    SIP_builder.insert_object_with_points(SIP_bs, "Wall Spline", pts, t - 2 * SKIN_THICKNESS, 0, SKIN_THICKNESS, 0, 0, entities_in_object)
                }

                add_horizontal_chases!
            end # fill_with_panels!
            #------------------------------------------------------
            # the outlet- and switch-height chases, stopped where the wall gets too low for them under the top plate
            def add_horizontal_chases!
                [CHASE_OUTLET_HEIGHT, CHASE_SWITCH_HEIGHT].each { |z|
                    span = geometry.span_at_least(plate_line, z + CHASE_RADIUS)
                    next if span.nil? || span[1] - span[0] < TWO_BY_THICKNESS
                    center = Geom::Point3d.new(span[0], wall_thickness / 2, z)
                    SIP_echase.new(center: center, family: entities_in_object, length: span[1] - span[0], orientation: HORIZONTAL, type: "Horizontal Chase")
                }
            end # add_horizontal_chases!
            #------------------------------------------------------
            def self.length_text(inches)
                inches.to_l.to_s
            rescue StandardError
                "#{inches.round(4)}\""
            end # length_text
            #------------------------------------------------------
            def pitch_text(a, b)
                format("%.2f:12", ((b[1] - a[1]) / (b[0] - a[0])).abs * 12)
            end # pitch_text
            #------------------------------------------------------
            # what was built, for the Ruby Console
            def report(layout = nil)
                l = ->(x) { SIP_whole_gable.length_text(x) }
                rakes = top_line.each_cons(2).map { |a, b| pitch_text(a, b) }.join(" / ")
                lines = []
                lines << "Whole gable wall: #{l.(wall_width)} wide, #{l.(wall_thickness)} thick"
                lines << "  shoulders #{l.(top_line.first[1])} (left) and #{l.(top_line.last[1])} (right), seen from outside"
                lines << "  apex #{l.(apex[1])} high, #{l.(apex[0])} from the left end; rakes #{rakes}"
                lines << "  panels#{layout ? " (#{layout})" : ''}: " + @spans.map { |a, b| l.(b - a) }.join(", ")
                @warnings.each { |w| lines << "  WARNING: #{w}" }
                lines.each { |line| puts(line) }
                lines
            end # report
        end # SIP_whole_gable
    end # SIP_structures
end # TLH_Structures_LLC
