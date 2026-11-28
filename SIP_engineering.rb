module TLH_Structures_LLC
  module SIP_structures
    module SIP_engineering
      
      # Murus ESR-4696 Wall Panel Allowable Loads
      # Transverse: Table 7 — Allowable Wall Uniform Transverse Loads (PSF), L/240 deflection limit
      # Axial:      Table 9 — Allowable Axial Loads (PLF), lateral brace spacing = panel height
      # Only 4-5/8", 6-1/2", and 8-1/4" are rated for wall use per ESR-4696 Table 7 footnote.
      # Height keys are in inches (converted from Murus table feet values).
      SIPA_LOADS = {
        4.625 => {
          "transverse" => { 96 => 25, 120 => 20, 144 => 16, 168 => 14 },
          "axial"      => { 96 => 3630, 120 => 3260, 144 => 2810 }
        },
        6.5 => {
          "transverse" => { 96 => 27, 120 => 21, 144 => 18, 168 => 15, 192 => 13, 216 => 12 },
          "axial"      => { 96 => 4070, 120 => 3890, 144 => 3660, 168 => 3390, 192 => 3090, 216 => 2790 }
        },
        8.25 => {
          "transverse" => { 96 => 28, 120 => 23, 144 => 19, 168 => 16, 192 => 14, 216 => 12, 240 => 11 },
          "axial"      => { 96 => 4240, 120 => 4130, 144 => 4000, 168 => 3830, 192 => 3640, 216 => 3430, 240 => 3190 }
        }
      }

      def self.run_check
        model = Sketchup.active_model
        
        # 1. UI Input Box for Local Environmental Data
        prompts = ["Wind Speed (MPH):", "Ground Snow Load (PSF):", "Supported Roof Span (ft):"]
        defaults = [90.0, 40.0, 24.0]
        input = UI.inputbox(prompts, defaults, "Local Engineering Parameters")
        
        return unless input # Exit if the user clicks Cancel
        
        wind_mph = input[0].to_f
        snow_psf = input[1].to_f
        roof_span_ft = input[2].to_f

        # 2. Physics Conversions
        # Convert MPH to PSF using simplified ASCE 7 formula
        wind_load_psf = 0.00256 * (wind_mph ** 2)
        
        # Convert Snow Load to PLF (Pounds per Linear Foot) on the walls
        # Dead load assumption: 15 PSF (SIP Roof + Shingles)
        total_roof_load_psf = snow_psf + 15.0
        tributary_width = roof_span_ft / 2.0
        axial_load_plf = total_roof_load_psf * tributary_width

        model.start_operation("Engineering Check", true)

        # 3. Clear results from any previous run
        all_panels = []
        extract_sips(model.active_entities, all_panels)
        all_panels.each { |p| p[:instance].material = nil }

        model.active_entities.grep(Sketchup::Text).each(&:erase!)

        # 4. Find Panels (Using our recursive search from the Nester)
        source = model.selection.empty? ? model.active_entities : model.selection
        panels = []
        extract_sips(source, panels)

        if panels.empty?
          UI.messagebox("No SIP panels found to test.")
          model.abort_operation
          return
        end

        failing_panels = 0

        # 4. Analyze the Panels
        panels.each do |panel_data|
          ent = panel_data[:instance]
          height = panel_data[:height]
          thickness = panel_data[:thickness]
          
          passes_wind = false
          passes_axial = false
          allowable_wind = 0
          allowable_axial = 0

          sipa_thickness = SIPA_LOADS.keys.min_by { |k| (k - thickness).abs }
          if SIPA_LOADS[sipa_thickness]
            thickness = sipa_thickness
          end
          if SIPA_LOADS[thickness]
            # Check Transverse (Wind)
            SIPA_LOADS[thickness]["transverse"].keys.sort.each do |max_h|
              if height <= max_h
                allowable_wind = SIPA_LOADS[thickness]["transverse"][max_h]
                passes_wind = wind_load_psf <= allowable_wind
                break
              end
            end

            # Check Axial (Crushing from Roof)
            SIPA_LOADS[thickness]["axial"].keys.sort.each do |max_h|
              if height <= max_h
                allowable_axial = SIPA_LOADS[thickness]["axial"][max_h]
                passes_axial = axial_load_plf <= allowable_axial
                break
              end
            end
          end

          # 5. Visual Feedback
          if !passes_wind || !passes_axial
            ent.material = "red"
            failing_panels += 1

            panel_id = ent.definition.description.to_s.strip
            panel_id = ent.definition.name if panel_id.empty?

            label  = "Panel: #{panel_id}\n"
            label += "FAIL:"
            label += " WIND (#{wind_load_psf.round} PSF > #{allowable_wind} PSF)" unless passes_wind
            label += " AXIAL (#{axial_load_plf.round} PLF > #{allowable_axial} PLF)" unless passes_axial
            label += "\n"

            unless passes_wind
              rec_t = recommend_thicker_for_wind(thickness, height, wind_load_psf)
              max_h = max_height_for_wind(thickness, wind_load_psf)
              label += "WIND FIX: use #{rec_t}\" panel" if rec_t
              label += " OR reduce height to #{inches_to_feet_inches(max_h)}" if max_h
              label += "\n"
            end

            unless passes_axial
              rec_t = recommend_thicker_for_axial(thickness, height, axial_load_plf)
              max_h = max_height_for_axial(thickness, axial_load_plf)
              label += "AXIAL FIX: use #{rec_t}\" panel" if rec_t
              label += " OR reduce height to #{inches_to_feet_inches(max_h)}" if max_h
            end

            pt = ent.bounds.center
            pt.z += (height / 2.0) + 10
            model.active_entities.add_text(label, pt)
          else
            # Paint passing panels GREEN
            ent.material = "green"
          end
        end
        
        model.commit_operation

        # 6. Final Engineering Report
        report = "Engineering Check Complete.\n\n"
        report += "Calculated Wind Pressure: #{wind_load_psf.round(1)} PSF\n"
        report += "Calculated Axial Load: #{axial_load_plf.round(1)} PLF\n\n"
        report += failing_panels > 0 ? "WARNING: #{failing_panels} panels FAILED.\nThey have been painted red and labeled." : "SUCCESS: All #{panels.length} panels passed!"
        
        UI.messagebox(report)
      end

      # -----------------------------------------------------------------------
      # Recommendation Helpers
      # -----------------------------------------------------------------------
      def self.inches_to_feet_inches(inches)
        ft = inches.to_i / 12
        inch = inches.to_i % 12
        "#{ft}'-#{inch}\""
      end

      # Next thicker standard panel that passes wind at this height; nil if none
      def self.recommend_thicker_for_wind(thickness, height, wind_load_psf)
        SIPA_LOADS.keys.sort.each do |t|
          next if t <= thickness
          SIPA_LOADS[t]["transverse"].keys.sort.each do |max_h|
            return t if height <= max_h && wind_load_psf <= SIPA_LOADS[t]["transverse"][max_h]
          end
        end
        nil
      end

      # Max allowable height for current thickness before wind fails; nil if already fails at smallest height
      def self.max_height_for_wind(thickness, wind_load_psf)
        return nil unless SIPA_LOADS[thickness]
        result = nil
        SIPA_LOADS[thickness]["transverse"].keys.sort.each do |max_h|
          result = max_h if wind_load_psf <= SIPA_LOADS[thickness]["transverse"][max_h]
        end
        result
      end

      # Next thicker standard panel that passes axial load at this height; nil if none
      def self.recommend_thicker_for_axial(thickness, height, axial_load_plf)
        SIPA_LOADS.keys.sort.each do |t|
          next if t <= thickness
          SIPA_LOADS[t]["axial"].keys.sort.each do |max_h|
            return t if height <= max_h && axial_load_plf <= SIPA_LOADS[t]["axial"][max_h]
          end
        end
        nil
      end

      # Max allowable height for current thickness before axial fails; nil if already fails at smallest height
      def self.max_height_for_axial(thickness, axial_load_plf)
        return nil unless SIPA_LOADS[thickness]
        result = nil
        SIPA_LOADS[thickness]["axial"].keys.sort.each do |max_h|
          result = max_h if axial_load_plf <= SIPA_LOADS[thickness]["axial"][max_h]
        end
        result
      end

      # -----------------------------------------------------------------------
      # Recursive Helper
      # -----------------------------------------------------------------------
      def self.extract_sips(entities_to_search, found_panels)
        entities_to_search.each do |ent|
          next unless ent.is_a?(Sketchup::ComponentInstance) || ent.is_a?(Sketchup::Group)

          if ent.is_a?(Sketchup::ComponentInstance) && ent.name == "SIP"
            sip = SIP_panel.new(object: ent)
            found_panels << {
              instance: ent,
              thickness: sip.thickness.to_f,
              height: sip.height.to_f
            }
          else
            children = ent.is_a?(Sketchup::Group) ? ent.entities : ent.definition.entities
            extract_sips(children, found_panels)
          end
        end
      end

    end
  end
end # TLH_Structures_LLC