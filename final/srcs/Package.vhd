library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
USE IEEE.STD_LOGIC_ARITH.ALL;
USE IEEE.STD_LOGIC_UNSIGNED.ALL;

package pack is
    function string_to_stdlogicvector(input_string : in string) return std_logic_vector;
    function stdlogicvector_to_string(input_vector : in std_logic_vector) return string;
end pack;
package body pack is
    function string_to_stdlogicvector(input_string : in string) return std_logic_vector is
        variable result : std_logic_vector(0 to input_string'length - 1);
    begin
        for i in input_string'range loop
            if input_string(i) = '0' then
                result(i - input_string'low) := '0';
            elsif input_string(i) = '1' then
                result(i - input_string'low) := '1';
            else
                result(i - input_string'low) := '0'; 
            end if;
        end loop;
        return result;
    end function;
    function stdlogicvector_to_string(input_vector : in std_logic_vector) return string is
        variable result : string(1 to input_vector'length);
    begin
        for i in input_vector'range loop
            if input_vector(i) = '0' then
                result(input_vector'length-i) := '0';
            elsif input_vector(i) = '1' then
                result(input_vector'length-i) := '1';
            else
                result(input_vector'length-i) := '0';
            end if;
        end loop;
        return result;
    end function;
end pack;


