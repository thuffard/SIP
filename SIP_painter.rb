module Sketchup
    module Extensions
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
                    #puts("Looking for: #{color_info[0]}/#{color_info[1]}/#{name}")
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
                    else
                        if materials[name]
                            #puts("Using an existing material: #{name}")
                            material = materials[name]
                        else
                            #find the file path to the texture/material
                            path = Sketchup.find_support_file color_info[0], color_info[1]
                            #Load the material
                            materials = Sketchup.active_model.materials
                            material = materials.load(path)
                            #puts("Loading a new material: #{material.display_name}/#{material.name}/#{material.texture}")
                        end # if
                    end # if
                    return material
                end # get_material
                #------------------------------------------------------
                def self.add_materials(face,type,reverse)
                    if reverse
                        face.reverse!
                    end
                    case type
                    when "skin"
                        color_info = ['Wood OSB.skm', 'Materials/Wood/']
                        face.material = self.get_material(color_info,"Wood OSB")
                        face.back_material = self.get_material(color_info,"Wood OSB")
                        return true
                    when  "lvl","glulam"
                        color_info = ['Wood Floor Dark.skm', 'Materials/Wood/']
                        face.material = self.get_material(color_info,"Wood Floor Dark")
                        face.back_material = self.get_material(color_info,"Wood Floor Dark")
                        return true
                    when "2x_wood"
                        color_info = ['Wood Cherry Original.skm', 'Materials/Wood/']
                        face.material = self.get_material(color_info,"Wood Cherry Original")
                        face.back_material = self.get_material(color_info,"Wood Cherry Original")
                        return true
                    when "foam"
                        color_info = [187,187,187]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.75
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.75
                        return true
                    when "echase"
                        color_info = [0,127,255]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.5
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.5
                        return true
                    when "ex_wall"
                        color_info = [254,222,173]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.75
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.75
                        return true
                    when "ex_roof"
                        color_info = [100,94,255]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.5
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.8
                        return true
                    when "in_roof"
                        color_info = [254,222,173]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.5
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.5
                        return true
                    when "in_wall"
                        color_info = [171,242,188]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.5
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.5
                        return true
                    when "side_wall"
                        color_info = [187,187,187]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.1
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.1
                        return true
                    when "side_roof"
                        color_info = [187,187,187]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.1
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.1
                        return true
                    when "window or door"
                        color_info = [236,236,236]
                        face.material = self.get_material(color_info,type)
                        face.material.alpha = 0.5
                        face.back_material = self.get_material(color_info,type)
                        face.back_material.alpha = 0.5
                        return true
                    else
                        return false #leave default color
                    end # case
                end # add_materials
            end # SIP_painter
        end # SIP_structures
    end # Extensions
end # Sketchup