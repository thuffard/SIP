module TLH_Structures_LLC
  module SIP_structures
    module SIP_nester
      
      # Standard Jumbo Blank Size (8' x 24')
      SHEET_WIDTH = 288.0 
      SHEET_HEIGHT = 96.0
      GAP = 1.0 # 1 inch kerf/gap between panels

      def self.run
        model = Sketchup.active_model
        model.start_operation("Nest SIP Panels", true)

        # 1. Determine where to search (Selection or Entire Model)
        source = model.selection.empty? ? model.active_entities : model.selection
        
        # 2. Run the recursive search to find nested SIPs
        panels = []
        extract_sips(source, panels)

        if panels.empty?
          UI.messagebox("No SIP panels found inside the selected assemblies. Try selecting the walls/roofs first.")
          model.abort_operation
          return
        end

        # 3. Sort panels by height (descending) for the Shelf Packing algorithm
        panels.sort_by! { |p| -p[:height] }

        # 4. Create the Nesting Layout Group at the top level
        nest_group = model.active_entities.add_group
        nest_group.name = "SIP Nesting Layout"
        
        current_x = 0.0
        current_y = 0.0
        row_height = 0.0
        sheet_offset_y = 0.0
        sheet_count = 1

        # Draw the first blank sheet
        draw_sheet(nest_group, current_x, sheet_offset_y)

        # 5. Pack the panels
        panels.each do |p|
          w = p[:width]
          h = p[:height]

          # Check if it fits in the current row horizontally
          if current_x + w > SHEET_WIDTH
            # Move up to a new row
            current_x = 0.0
            current_y += row_height + GAP
            row_height = 0.0
          end

          # Check if the new row pushes us off the top of the sheet
          if current_y + h > SHEET_HEIGHT
            # Move to a completely new blank sheet
            sheet_offset_y += SHEET_HEIGHT + 48.0 # 4 ft space between sheets
            current_x = 0.0
            current_y = 0.0
            row_height = 0.0
            sheet_count += 1
            draw_sheet(nest_group, current_x, sheet_offset_y)
          end

          # Place a flat copy of the panel
          rotation = Geom::Transformation.rotation(ORIGIN, X_AXIS, -90.degrees)
          translation = Geom::Transformation.translation([current_x, current_y + sheet_offset_y, 0])
          
          # Add the instance to our nesting group
          nest_group.entities.add_instance(p[:definition], translation * rotation)

          # Update cursors
          current_x += w + GAP
          row_height = h if h > row_height
        end

        # 6. Move the entire Nesting Layout 150 feet (1800 inches) to the right of the Origin (Positive X)
        offset = Geom::Transformation.translation([1800.0, 0, 0])
        nest_group.transform!(offset)

        model.commit_operation
        UI.messagebox("Nesting Complete!\nFound #{panels.length} panels.\nUsed #{sheet_count} (8x24) Blank Sheets.")
      end

      # -----------------------------------------------------------------------
      # Recursive Helper: Digs into Walls, Floors, and Roofs to find SIPs
      # -----------------------------------------------------------------------
      def self.extract_sips(entities_to_search, found_panels)
        entities_to_search.each do |ent|
          if ent.is_a?(Sketchup::ComponentInstance) || ent.is_a?(Sketchup::Group)
            
            is_sip = false
            if ent.is_a?(Sketchup::ComponentInstance) && ent.get_attribute("SIP_attributes", "TYPE") == "SIP"
              is_sip = true
            elsif ent.name.downcase.include?("sip") || (ent.is_a?(Sketchup::ComponentInstance) && ent.definition.name.downcase.include?("sip"))
              is_sip = true
            end

            if is_sip
              bounds = ent.is_a?(Sketchup::ComponentInstance) ? ent.definition.bounds : ent.bounds
              w = bounds.width
              h = bounds.height
              found_panels << { definition: ent.is_a?(Sketchup::ComponentInstance) ? ent.definition : ent, width: w, height: h }
            else
              children = ent.is_a?(Sketchup::Group) ? ent.entities : ent.definition.entities
              extract_sips(children, found_panels)
            end
            
          end
        end
      end

      # -----------------------------------------------------------------------
      # Helper: Draw the blank OSB sheet
      # -----------------------------------------------------------------------
      def self.draw_sheet(group, x, y)
        pts = [
          [x, y, -0.1], 
          [x + SHEET_WIDTH, y, -0.1], 
          [x + SHEET_WIDTH, y + SHEET_HEIGHT, -0.1], 
          [x, y + SHEET_HEIGHT, -0.1]
        ]
        face = group.entities.add_face(pts)
        face.material = "Burlywood" 
        group.entities.add_text("8x24 Blank Sheet", [x, y + SHEET_HEIGHT + 5, 0])
      end

    end
  end
end # TLH_Structures_LLC