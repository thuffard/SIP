module TLH_Structures_LLC
    module SIP_structures
        # Plain 2D geometry for the whole-gable wall (SIP_whole_gable). No SketchUp calls here, so it can be
        # checked outside SketchUp. Points are [u, z] in inches: u runs along the wall, left to right as seen
        # from OUTSIDE, z is up. A "top line" is the wall's top edge from the left end to the right end:
        # [[0, left shoulder], ..., apex, ..., [width, right shoulder]], z measured from the bottom of the wall.
        module SIP_gable_geometry
            TOL = 0.001
            SLOPE_MIN = 0.001 # rise per inch of run; anything flatter counts as level

            module_function

            #------------------------------------------------------
            # Drop repeated points and points that lie on the line between their neighbours (closed loop).
            def simplify(loop)
                pts = []
                loop.each { |p|
                    p = [p[0].to_f, p[1].to_f]
                    pts << p unless pts.any? && same?(pts.last, p)
                }
                pts.pop while pts.size > 1 && same?(pts.first, pts.last)
                changed = true
                while changed && pts.size > 3
                    changed = false
                    pts.each_index { |i|
                        a, b, c = pts[i - 1], pts[i], pts[(i + 1) % pts.size]
                        len = Math.hypot(c[0] - a[0], c[1] - a[1])
                        cross = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
                        if len < TOL || cross.abs / len < TOL
                            pts.delete_at(i)
                            changed = true
                            break
                        end # if
                    }
                end # while
                pts
            end # simplify
            #------------------------------------------------------
            def same?(a, b)
                (a[0] - b[0]).abs < TOL && (a[1] - b[1]).abs < TOL
            end # same?
            #------------------------------------------------------
            # loop: a face's outer loop in [u, z]. Finds the gable in it: the apex (highest point of the top
            # edge) and, walking down each rake while the top edge keeps sloping, the two shoulders. The face may
            # be bigger than the gable (an eave wall in the same plane, Mayfield's south wall); the gable is the
            # part under the rakes. Returns {left:, right:, bottom:, top:} with top in the loop's own [u, z].
            def find_gable(loop)
                pts = simplify(loop)
                raise ArgumentError, "The face outline needs at least 3 corners." if pts.size < 3
                n = pts.size
                umin = pts.map { |p| p[0] }.min
                umax = pts.map { |p| p[0] }.max
                il = (0...n).select { |i| (pts[i][0] - umin).abs < TOL }.max_by { |i| pts[i][1] }
                ir = (0...n).select { |i| (pts[i][0] - umax).abs < TOL }.max_by { |i| pts[i][1] }
                chains = [walk(pts, il, ir, 1), walk(pts, il, ir, -1)]
                top = chains.max_by { |c| [c.map { |p| p[1] }.max, c.sum { |p| p[1] } / c.size] }
                zmax = top.map { |p| p[1] }.max
                lo = top.index { |p| (p[1] - zmax).abs < TOL }
                hi = lo
                hi += 1 while hi + 1 < top.size && (top[hi + 1][1] - zmax).abs < TOL
                l = lo
                l -= 1 while l > 0 && rising?(top[l - 1], top[l])
                r = hi
                r += 1 while r < top.size - 1 && falling?(top[r], top[r + 1])
                if l == lo && r == hi
                    raise ArgumentError, "No sloped top edge found: the face is not a gable."
                end # if
                gable_top = top[l..r]
                bottom = pts.map { |p| p[1] }.min
                { left: gable_top.first[0], right: gable_top.last[0], bottom: bottom, top: gable_top }
            end # find_gable
            #------------------------------------------------------
            def walk(pts, from, to, step)
                chain = [pts[from]]
                i = from
                while i != to
                    i = (i + step) % pts.size
                    chain << pts[i]
                end # while
                chain
            end # walk
            #------------------------------------------------------
            # a is left of b and b is higher
            def rising?(a, b)
                du = b[0] - a[0]
                du > TOL && (b[1] - a[1]) / du > SLOPE_MIN
            end # rising?
            #------------------------------------------------------
            # a is left of b and b is lower
            def falling?(a, b)
                du = b[0] - a[0]
                du > TOL && (a[1] - b[1]) / du > SLOPE_MIN
            end # falling?
            #------------------------------------------------------
            # Checks a top line in wall coordinates (u from 0 to width, z above the bottom); returns it as floats.
            def check_top_line(top, width, min_shoulder)
                top = top.map { |u, z| [u.to_f, z.to_f] }
                raise ArgumentError, "The top line needs at least 2 points (left and right shoulder)." if top.size < 2
                raise ArgumentError, "The top line must start over the bottom-left corner (it starts #{top.first[0].round(3)}\" along)." if top.first[0].abs > 0.5
                raise ArgumentError, "The top line must end over the bottom-right corner (it ends #{(width - top.last[0]).round(3)}\" short)." if (top.last[0] - width).abs > 0.5
                top.first[0] = 0.0
                top.last[0] = width.to_f
                top.each_cons(2) { |a, b|
                    raise ArgumentError, "The top line must run left to right with no vertical steps." unless b[0] - a[0] > TOL
                }
                [top.first[1], top.last[1]].each { |h|
                    raise ArgumentError, "A shoulder is only #{h.round(3)}\" high; this builder needs at least #{min_shoulder}\" (use Add SIP Complex Wall for a triangle)." if h < min_shoulder
                }
                top
            end # check_top_line
            #------------------------------------------------------
            # z of a polyline (left to right) at u, held level past its ends
            def z_at(line, u)
                return line.first[1] if u <= line.first[0]
                return line.last[1] if u >= line.last[0]
                line.each_cons(2) { |a, b|
                    if u <= b[0]
                        return a[1] + (b[1] - a[1]) * (u - a[0]) / (b[0] - a[0])
                    end # if
                }
                line.last[1]
            end # z_at
            #------------------------------------------------------
            # The top line moved down into the wall by depth, square to each edge, mitred where edges meet and
            # cut plumb at the two ends: the underside of the top plates.
            def offset_down(top, depth)
                lines = top.each_cons(2).map { |a, b|
                    du = b[0] - a[0]
                    dz = b[1] - a[1]
                    len = Math.hypot(du, dz)
                    v = [du / len, dz / len]
                    nrm = [v[1], -v[0]] # pointing down into the wall
                    [[a[0] + nrm[0] * depth, a[1] + nrm[1] * depth], v]
                }
                inner = [plumb(lines.first, top.first[0])]
                lines.each_cons(2) { |l1, l2| inner << intersect(l1, l2) }
                inner << plumb(lines.last, top.last[0])
                inner
            end # offset_down
            #------------------------------------------------------
            def plumb(line, u)
                (p, v) = line
                [u, p[1] + v[1] * (u - p[0]) / v[0]]
            end # plumb
            #------------------------------------------------------
            def intersect(l1, l2)
                (p, v), (q, w) = l1, l2
                den = v[0] * w[1] - v[1] * w[0]
                return q if den.abs < 1e-9
                t = ((q[0] - p[0]) * w[1] - (q[1] - p[1]) * w[0]) / den
                [p[0] + v[0] * t, p[1] + v[1] * t]
            end # intersect
            #------------------------------------------------------
            # Outline of the part of the wall between u0 and u1, from z_bottom up to a polyline:
            # [[u0, zb], [u1, zb], [u1, line(u1)], corners of the line between u1 and u0, [u0, line(u0)]]
            def region(line, u0, u1, z_bottom)
                pts = [[u0, z_bottom], [u1, z_bottom], [u1, z_at(line, u1)]]
                line.reverse_each { |p| pts << p if p[0] > u0 + TOL && p[0] < u1 - TOL }
                pts << [u0, z_at(line, u0)]
                pts
            end # region
            #------------------------------------------------------
            # Panels laid along [from, to]: dir 1 starts at from, -1 starts at to. Each panel is panel_width
            # wide with gap between, and the last one is whatever is left.
            def lay(from, to, dir, panel_width, gap)
                spans = []
                if dir > 0
                    a = from
                    while to - a > TOL
                        b = [a + panel_width, to].min
                        spans << [a, b]
                        a = b + gap
                    end # while
                else
                    b = to
                    while b - from > TOL
                        a = [b - panel_width, from].max
                        spans.unshift([a, b])
                        b = a - gap
                    end # while
                end # if
                spans
            end # lay
            #------------------------------------------------------
            # layout (as seen from outside): "Left", "Right", "Joint at apex" or "Centred on apex".
            # Returns [spans, warnings]; a piece narrower than min_piece is left out, with a warning.
            def panel_spans(width, apex_u, layout, panel_width, gap, min_piece)
                case layout.to_s.downcase
                when "left"
                    spans = lay(0.0, width, 1, panel_width, gap)
                when "right"
                    spans = lay(0.0, width, -1, panel_width, gap)
                when /joint/
                    spans = lay(0.0, apex_u - gap / 2.0, -1, panel_width, gap) +
                            lay(apex_u + gap / 2.0, width, 1, panel_width, gap)
                when /cent/
                    c0 = [apex_u - panel_width / 2.0, 0.0].max
                    c1 = [apex_u + panel_width / 2.0, width].min
                    spans = lay(0.0, c0 - gap, -1, panel_width, gap) + [[c0, c1]] +
                            lay(c1 + gap, width, 1, panel_width, gap)
                else
                    raise ArgumentError, "Unknown panel layout #{layout.inspect}: use Left, Right, Joint at apex or Centred on apex."
                end # case
                warnings = []
                kept = spans.select { |a, b|
                    if b - a < min_piece
                        warnings << "A #{(b - a).round(3)}\" panel (at #{a.round(3)}\" to #{b.round(3)}\" from the left) was needed. It was not added: please take note and address manually."
                        false
                    else
                        true
                    end # if
                }
                [kept, warnings]
            end # panel_spans
            #------------------------------------------------------
            # centre of each joint between neighbouring panels
            def joints(spans, gap)
                spans.each_cons(2).select { |(_, b), (a, _)| a - b < 2 * gap + TOL }.map { |(_, b), (a, _)| (a + b) / 2.0 }
            end # joints
            #------------------------------------------------------
            # [u0, u1] where the polyline is at least z high (nil if nowhere); the line is a gable, so this is
            # one stretch
            def span_at_least(line, z)
                found = []
                line.each_cons(2) { |a, b|
                    if a[1] >= z && b[1] >= z
                        found << a[0] << b[0]
                    elsif a[1] >= z || b[1] >= z
                        x = a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1])
                        found << x << (a[1] >= z ? a[0] : b[0])
                    end # if
                }
                found.empty? ? nil : [found.min, found.max]
            end # span_at_least
            #------------------------------------------------------
            # Polygon area (shoelace), for checks
            def area(pts)
                s = 0.0
                pts.each_index { |i|
                    a, b = pts[i - 1], pts[i]
                    s += a[0] * b[1] - b[0] * a[1]
                }
                (s / 2.0).abs
            end # area
        end # SIP_gable_geometry
    end # SIP_structures
end # TLH_Structures_LLC
