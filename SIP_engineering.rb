module TLH_Structures_LLC
  module SIP_structures
    module SIP_engineering
      
      # Simplified SIPA Transverse (Wind) and Axial (Crushing) Loads for OSB/EPS
      # Format: { thickness => { "transverse" => { max_height_inches => max_psf }, "axial" => { max_height_inches => max_plf } } }
      SIPA_LOADS = {
        4.5 => { 
          "transverse" => { 96 => 28, 120 => 18, 144 => 12 },
          "axial" => { 96 => 2400, 120 => 2000, 144 => 1500 }
        },
        6.5 => { 
          "transverse" => { 96 => 42, 120 => 29, 144 => 20 },
          "axial" => { 96 => 3200, 120 => 2800, 144 => 2200 }
        },
        8.25 => {
          "transverse" => { 120 => 40, 144 => 28, 216 => 14 },
          "axial" => { 120 => 4000, 144 => 3500, 216 => 2000 }
        },
        10.25 => {
          "transverse" => { 144 => 45, 216 => 22, 288 => 12 },
          "axial" => { 144 => 4500, 216 => 3000, 288 => 1500 }
        }
      }

      def self.run_check
        model = Sketchup.active_model
        
        # 1. UI Input Box for Local Environmental Data
        prompts = ["Wind Speed (MPH):", "Ground Snow Load (PSF):", "Supported Roof Span (ft):"]
        defaults = [115.0, 40.0, 24.0]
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
        
        # 3. Find Panels (Using our recursive search from the Nester)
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
            # Paint failing panel RED
            ent.material = "red"
            failing_panels += 1
            
            # Add a 3D Text Warning Label above the panel
            failure_reason = "FAIL: "
            failure_reason += "WIND (#{wind_load_psf.round} > #{allowable_wind} limit) " unless passes_wind
            failure_reason += "AXIAL (#{axial_load_plf.round} > #{allowable_axial} limit)" unless passes_axial
            
            pt = ent.bounds.center
            pt.z += (height / 2.0) + 10 # Place text 10 inches above the panel
            model.active_entities.add_text(failure_reason, pt)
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
      # Recursive Helper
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
              found_panels << { 
                instance: ent, 
                thickness: bounds.depth.to_f, 
                height: bounds.height.to_f 
              }
            else
              children = ent.is_a?(Sketchup::Group) ? ent.entities : ent.definition.entities
              extract_sips(children, found_panels)
            end
            
          end
        end
      end

    end
  end
end # TLH_Structures_LLC