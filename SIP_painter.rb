module TLH_Structures_LLC
    module SIP_structures
        # Methods for controlling the appearance of the model
        module SIP_painter
            #-------------------------------------------------------
            def self.colors
                model = Sketchup.active_model
                entities = model.active_entities

                materials = Sketchup.active_model.materials
                number_materials = materials.length
                UI.messagebox("Your model has " + number_materials.to_s + " materials.")
                for material in materials
                    print_material(material)
                end # for
            end # colors
            #------------------------------------------------------
            def self.print_material(material)
                if material.texture
                    UI.messagebox("Texture: #{material.texture}-#{material.texture.filename}-#{material.display_name}-#{material.name}.")
                else
                    UI.messagebox("Color: #{material}-#{material.color}-#{material.display_name}-#{material.name}-#{material.alpha}.")
                end # if
            end # print_material
            #------------------------------------------------------
            def self.get_material(color_info,name)
                puts("Looking for: #{color_info[0]}/#{color_info[1]}/#{name}")
                materials = Sketchup.active_model.materials
                if color_info.length == 3
                    if materials[name]
                        #puts("Using an existing color: #{name}")
                        material = materials[name]
                    else
                        #puts("Creating a new color: #{name}")
                        material = materials.add(name)
                        material.color = Sketchup::Color.new(color_info[0], color_info[1], color_info[2])
                    end # if
                else # This branch handles materials loaded from files (.skm)
                    if materials[name]
                        #puts("Using an existing material: #{name}")
                        material = materials[name]
                    else
                        #find the file path to the texture/material
                        path = Sketchup.find_support_file color_info[0], color_info[1] # color_info[0] is filename, color_info[1] is path
                        if path.nil?
                            # Handle the case where the material file is not found
                            UI.messagebox("ERROR: Material file '#{color_info[0]}' not found in '#{color_info[1]}'. Please ensure it exists in your SketchUp Materials folder.")
                            # You need to decide what to do here.
                            # Option 1: Return nil (and handle nil in add_materials)
                            return nil
                            # Option 2: Return a default placeholder material
                            # material = materials.add("Missing Material")
                            # material.color = Sketchup::Color.new(255, 0, 0, 0.5) # Red translucent for missing
                            # return material
                        else
                            #Load the material
                            # The 'materials' variable is already correctly set from Sketchup.active_model.materials
                            material = materials.load(path)
                            if material.nil?
                                # Handle the case where loading failed even if path was found (less common)
                                UI.messagebox("ERROR: Failed to load material from path: #{path}")
                                return nil
                            end
                            puts("Name: #{material.name}")
                            puts("Texture: #{material.texture}")
                            puts("Display Name: #{material.display_name}")
                        end # if path.nil?
                    end # if materials[name]
                end # if color_info.length == 3
                return material
            end # get_material
            #------------------------------------------------------
            def self.add_materials(face,type,reverse)
                if reverse
                    face.reverse!
                end
                
                # IMPORTANT: Define a default material for cases where get_material returns nil
                default_material = Sketchup.active_model.materials["Default Color"] || Sketchup.active_model.materials.add("Default Color")
                default_material.color = Sketchup::Color.new(128, 128, 128) # Grey

                case type
                when "skin"
                    color_info = ['Wood OSB.skm', 'Materials/Wood/']
                    mat = self.get_material(color_info,"Wood OSB")
                    face.material = mat || default_material # Use default if mat is nil
                    face.back_material = mat || default_material
                    return true
                when "ply"
                    color_info = ['Wood Plywood Knots.skm', 'Materials/Wood/']
                    mat = self.get_material(color_info,"Wood Plywood Knots")
                    face.material = mat || default_material
                    face.back_material = mat || default_material
                    return true
                when  "lvl","glulam"
                    color_info = ['Wood Floor Dark.skm', 'Materials/Wood/']
                    mat = self.get_material(color_info,"Wood Floor Dark")
                    face.material = mat || default_material
                    face.back_material = mat || default_material
                    return true
                when "2x_wood"
                    color_info = ['Wood Cherry Original.skm', 'Materials/Wood/']
                    mat = self.get_material(color_info,"Wood Cherry Original")
                    face.material = mat || default_material
                    face.back_material = mat || default_material
                    return true
                when "foam"
                    color_info = [187,187,187]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.75 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.75 unless mat.nil?
                    return true
                when "echase"
                    color_info = [0,127,255]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.5 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.5 unless mat.nil?
                    return true
                when "ex_wall"
                    color_info = [254,222,173]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.75 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.75 unless mat.nil?
                    return true
                when "ex_roof","ex_floor"
                    color_info = [100,94,255]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.5 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.8 unless mat.nil?
                    return true
                when "in_roof","in_floor"
                    color_info = [254,222,173]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.5 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.5 unless mat.nil?
                    return true
                when "in_wall"
                    color_info = [171,242,188]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.5 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.5 unless mat.nil?
                    return true
                when "side_wall"
                    color_info = [187,187,187]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.1 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.1 unless mat.nil?
                    return true
                when "side_roof","side_floor"
                    color_info = [187,187,187]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.1 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.1 unless mat.nil?
                    return true
                when "window or door"
                    color_info = [0,0,0]
                    mat = self.get_material(color_info,type)
                    face.material = mat || default_material
                    face.material.alpha = 0.12 unless mat.nil?
                    face.back_material = mat || default_material
                    face.back_material.alpha = 0.12 unless mat.nil?
                    return true
                else
                    return false #leave default color
                end # case
            end # add_materials
        end # SIP_painter
    end # SIP_structures
end # TLH_Structures_LLC