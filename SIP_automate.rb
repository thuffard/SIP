module TLH_Structures_LLC
    module SIP_structures
        # SIP_builder plays the role of builder managing the large assemblies: eave_wall, gable wall, and roof
        module SIP_automate
            #------------------------------------------------------
            def self.import()
                SKETCHUP_CONSOLE.clear

                puts RUBY_VERSION

                # Get the path to the CSV file
                csv_path = UI.openpanel('Open CSV file', '', 'CSV files|*.csv||')
               
                # Open the CSV file and read the data
                csv_data = CSV.read(csv_path, headers: true)
        

                # Create a new SketchUp model
                model = Sketchup.active_model
                entities = model.entities

                puts("Rows: #{csv_data.count}")
                puts("Data: #{csv_data}")
                # Loop through the data and create 3D objects
                wall_line = []
                floor_points = []
                roof_points = []

                csv_data.each do |row|
                    # Get the dimensions from the row data
                    item = row['Item']
                    puts("Type of: #{item}")
                    side_of_house = row['Side of House']
                    length = row['Length'].to_f
                    puts("Length: #{length}")
                    width = row['Width'].to_f
                    height = row['Height'].to_f
                    thickness = row['Thickness'].to_f

                    x1 = row['X1'].to_f
                    y1 = row['Y1'].to_f
                    z1 = row['Z1'].to_f

                    x2 = row['X2'].to_f
                    y2 = row['Y2'].to_f
                    z2 = row['Z2'].to_f

                    wing = row['Overhang'].to_f
                    center_line = row['Center'].to_f
                    insert = row['Insert']

                    case item
                    when "Eave Wall"
                        wall_line[0] = Geom::Point3d.new(x1,y1,z1)
                        wall_line[1] = Geom::Point3d.new(x2,y2,z2) 
                        panel_width = row['Panel Width'] || "8ft"   # draw_eave_wall's 6th argument (4ft|8ft)
                        SIP_builder.draw_eave_wall(side_of_house,length,height,thickness,wall_line,panel_width)
                    when "Floor"
                        floor_points[0] = Geom::Point3d.new(x1,y1,z1)
                        floor_points[1] = Geom::Point3d.new(x1,y2,z1)
                        floor_points[2] = Geom::Point3d.new(x2,y2,z1)   
                        floor_points[3] = Geom::Point3d.new(x2,y1,z1)
                        SIP_builder.draw_floor(floor_points,thickness,VERTICAL) 
                    when "Roof"
                        roof_points[2] = Geom::Point3d.new(x1,y1,z1)
                        roof_points[1] = Geom::Point3d.new(x1,y2,z1)
                        roof_points[0] = Geom::Point3d.new(x2,y2,z1)
                        roof_points[3] = Geom::Point3d.new(x2,y1,z1)
                        selection = entities.add_face(roof_points)
                        roof_panel_width = row['Panel Width'] || "8ft"   # draw_gable_roof's 10th argument (4ft|8ft)
                        SIP_builder.draw_gable_roof(selection,thickness,0,wing,0,SQUARE_CUT,wing,SQUARE_CUT,VERTICAL,roof_panel_width)
                        # SIP_builder.draw_gable_roof(selection,thickness,right_rake_overhang,left_rake_overhang,eave_overhang,eave_style,ridge_overhang,ridge_style,orientation,default_panel_width) 
                        
                        # remove the roof face created above
                        entities_to_remove = [selection]
                        selection.parent.entities.erase_entities(entities_to_remove)
                    when "Door"
                        SIP_tools.start_undo("Add Door",true)
                        puts("Insert: #{insert}") #if DEBUG
                        model = Sketchup.active_model
                        entities = model.active_entities
                        entities.each do |entity|
                            if entity.is_a?(Sketchup::ComponentInstance)
                                puts("Name: #{entity.definition.name}") #if DEBUG
                                if entity.definition.name == insert
                                    type = entity.get_attribute(SIP_DICTIONARY,TYPE)
                                    definition = entity.get_attribute(SIP_DICTIONARY,DEFINITION)
                                    wall = SIP_wall.new(type:type,definition:definition,object:entity)            
                                    puts("Found: #{wall.definition}")#if DEBUG
                                    structure_type = "Beam Header"
                                    ro_width = width
                                    puts("RO_Width: #{ro_width}")
                                    ro_height = height
                                    header_height = height
                                    center_line = wall.width-center_line
                                    # add door opening to wall face
                                    door = SIP_builder.insert_object(SIP_door,structure_type,ro_width, ro_height,wall.thickness,center_line-ro_width/2,0,header_height-ro_height,0,0,0,wall.entities_in_object)
                                    #self.insert_object(class_type,type,length,width,thickness,x,y,z,angle_in_degrees_x_plane,angle_in_degrees_y_plane,angle_in_degrees_z_plane,entities_in_object)

                                    SIP_door_installer.add_beam_header(wall,door)
                                end # if
                            end # if
                        end # do
                        SIP_tools.stop_undo

                    else 
                        puts("Item Not Found: #{item}")
                    end #case
                end # do
            end #import
            #------------------------------------------------------
        end # SIP_automate
    end # SIP_structures
end # TLH_Structures_LLC
