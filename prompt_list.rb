module TLH_Structures_LLC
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
            end # constant_array
            #------------------------------------------------------
            def create_inches(temp)
                #puts("Temp: #{temp}")
                len_temp = temp.length
                ft_index = temp.rindex('\'')
                fraction_index = temp.rindex("/")
                #puts("Foot Index: #{ft_index} Fraction Index: #{fraction_index}")

                if not(ft_index.nil?)
                        feet = (temp[0,ft_index])
                end # if
                #puts("Feet: #{feet}")
                if not(fraction_index.nil?)
                    fraction = temp[len_temp-4,3]
                end # if
                if (not(fraction_index.nil?) && not(ft_index.nil?)) && (fraction_index>4)
                    inches = temp[ft_index+2,len_temp-(fraction_index+1)]
                    #puts("Inches0: #{inches}")
                elsif not(fraction_index.nil?) && ft_index.nil?
                    inches = temp[0,len_temp-(fraction_index+1)]
                    #puts("Inches1: #{inches}")
                elsif (not(ft_index.nil?) && (len_temp != ft_index) && (fraction_index.nil?)) 
                    inches = temp[ft_index+2,len_temp-(ft_index+3)]
                    #puts("Inches2: #{inches}")
                elsif len_temp == ft_index 
                end # if
                total = 0
                if feet.to_i
                    total = 12*feet.to_i
                end # if
                #puts("Total: #{total}#{inches.to_i}")
                if inches.to_i
                    total = total + inches.to_i
                end #if
                temp = total.to_s
                if fraction
                    temp = temp.concat(" ")
                    temp.concat(fraction.to_s)
                end #if
                #puts("Return: #{temp}")
                return temp
            end # create_inches
            #------------------------------------------------------
            def prompt
                prompt_str = ""
                length = @constant_array.count
                count = 1
                @constant_array.each {|item| 
                    temp = item.inch.to_s
                    temp = create_inches(temp)                        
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
                    string_array[count] = create_inches(temp_string)
                    count += 1
                } # each
                return string_array
            end # string_array
            #------------------------------------------------------
            def convert_from_string(string)
                len_string = string.length
                string = string[0,len_string-2]
                index = string_array.index(string)

                return @constant_array[index]                   
            end # convert_from_string
            #------------------------------------------------------
            def text(value)
                puts("Constant array: #{@constant_array}")
                index = @constant_array.index(value)
                return_value = string_array[index]
                return_value.concat("''")
                return return_value
            end # text
        end # SIP_prompt_list
    end # SIP_structures
end # TLH_Structures_LLC