module Sketchup
    module Extensions
        module SIP_structures
            # SIP_prompt_list class facilitates conversion of CONSTANT arrays to
            # drop down lists
            class SIP_prompt_list
                attr_reader :constant_array
                def initialize(**opts)
                    @constant_array = opts[:constant_array]
                end # initialize
                #------------------------------------------------------
                def constant_array
                    @constant_array
                end
                #------------------------------------------------------
                def creat_inches(temp)
                    len_temp = temp.length
                    ft_index = temp.rindex('\'')
                    fraction_index = temp.rindex("/")

                    #puts("String: #{temp}")
                    #puts("Length: #{len_temp}")
                    #puts("Feet Index: #{ft_index}")
                    #puts("Fraction Index: #{fraction_index}")
                    if not(ft_index.nil?)
                            feet = (temp[0,ft_index])
                            #puts("Feet: #{feet}")
                    end # if
                    if not(fraction_index.nil?)
                        fraction = temp[len_temp-4,3]
                        #puts("Fraction: #{fraction}")
                    end # if
                    if (not(fraction_index.nil?) && not(ft_index.nil?))
                        inches = temp[ft_index+2,len_temp-(fraction_index+1)]
                        #puts("Inches with fraction: #{inches}")
                    elsif not(fraction_index.nil?)
                        inches = temp[0,len_temp-(fraction_index+1)]
                        #puts("Inches Only: #{inches}")
                    elsif (not(ft_index.nil?) && (len_temp != ft_index))
                        inches = temp[ft_index+2,len_temp-(ft_index+3)]
                        #puts("Inches: #{inches}")
                    elsif len_temp == ft_index 
                        #puts("Just feet")
                    end # if
                    total = 0
                    if feet.to_i
                        total = 12*feet.to_i
                    end # if
                    if inches.to_i
                        total = total + inches.to_i
                    end #if
                    temp = total.to_s
                    if fraction
                        #puts("Adding fraction")
                        temp = temp.concat(" ")
                        temp.concat(fraction.to_s)
                    end #if
                    return temp
                end # create_inches
                #------------------------------------------------------
                def prompt
                    prompt_str = ""
                    length = @constant_array.count
                    count = 1
                    @constant_array.each {|item| 
                        temp = item.inch.to_s
=begin                        
                        len_temp = temp.length
                        ft_index = temp.rindex('\'')
                        fraction_index = temp.rindex("/")

                        puts("String: #{temp}")
                        #puts("Length: #{len_temp}")
                        #puts("Feet Index: #{ft_index}")
                        #puts("Fraction Index: #{fraction_index}")
                        if not(ft_index.nil?)
                                feet = (temp[0,ft_index])
                                puts("Feet: #{feet}")
                        end # if
                        if not(fraction_index.nil?)
                            fraction = temp[len_temp-4,3]
                            puts("Fraction: #{fraction}")
                        end # if
                        if (not(fraction_index.nil?) && not(ft_index.nil?))
                            inches = temp[ft_index+2,len_temp-(fraction_index+1)]
                            puts("Inches with fraction: #{inches}")
                        elsif not(fraction_index.nil?)
                            inches = temp[0,len_temp-(fraction_index+1)]
                            puts("Inches Only: #{inches}")
                        elsif (not(ft_index.nil?) && (len_temp != ft_index))
                            inches = temp[ft_index+2,len_temp-(ft_index+3)]
                            puts("Inches: #{inches}")
                        elsif len_temp == ft_index 
                            puts("Just feet")
                        end # if
                        total = 0
                        if feet.to_i
                            total = 12*feet.to_i
                        end # if
                        if inches.to_i
                            total = total + inches.to_i
                        end #if
                        temp = total.to_s
                        if fraction
                            puts("Adding fraction")
                            temp = temp.concat(" ")
                            temp.concat(fraction.to_s)
                        end #if
=end
                        temp = creat_inches(temp)                        
                        temp = temp.concat("''")
                        prompt_str.concat(temp)
                        if count != length
                            prompt_str.concat("|")
                        end # if
                        count += 1
                    } # each
                    
                    return prompt_str
                end # prompt
                #------------------------------------------------------
                def string_array
                    string_array = []
                    count = 0
                    blank = ""
                    @constant_array.each {|item|
                        temp_string = item.inch.to_s
                        string_array[count] = creat_inches(temp_string)
                        count += 1
                    } # each
                    return string_array
                end # string_array
                #------------------------------------------------------
                def convert_from_string(string)
                    #puts("String: #{string}")
                    len_string = string.length
                    string = string[0,len_string-2]
                    #puts("String: #{string}")

=begin                    
                    string_array = []
                    count = 0
                    blank = ""
                    @constant_array.each {|item|
                        temp_string = item.inch.to_s
                        #len_temp_string = temp_string.length
                        string_array[count] = creat_inches(temp_string)#temp_string[0,len_temp_string-1]
                        count += 1
                    } # each
                    #puts("String array: #{string_array}")
=end
                    index = string_array.index(string)

                    return @constant_array[index]                   
                end # convert_from_string
                #------------------------------------------------------
                def text(value)
                    puts("Value: #{value}")
                    puts("Constant array: #{@constant_array}")
                    index = @constant_array.index(value)
                    puts("String array: #{string_array}")
                    return_value = string_array[index]
                    return_value.concat("''")
                    return return_value
                end
            end # SIP_prompt_list
        end # SIP_structures
    end # Extensions
end # Sketchup