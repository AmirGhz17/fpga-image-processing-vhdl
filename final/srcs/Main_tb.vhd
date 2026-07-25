library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use work.pack.all;

entity process_tb is
end process_tb;

architecture Behavioral of process_tb is
    component process_main
        Port (
            clk         : in  STD_LOGIC;
            reset       : in  STD_LOGIC;
            r_bin       : in  STD_LOGIC_VECTOR(7 downto 0);
            g_bin       : in  STD_LOGIC_VECTOR(7 downto 0);
            b_bin       : in  STD_LOGIC_VECTOR(7 downto 0);
            mode        : in  STD_LOGIC;
            processed_r : out STD_LOGIC_VECTOR(7 downto 0);
            processed_g : out STD_LOGIC_VECTOR(7 downto 0);
            processed_b : out STD_LOGIC_VECTOR(7 downto 0);
            percent     : in  integer
        );
    end component;

    signal clk         : STD_LOGIC := '0';
    signal reset       : STD_LOGIC := '0';
    signal r_bin       : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal g_bin       : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal b_bin       : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal mode        : STD_LOGIC;
    signal processed_r : STD_LOGIC_VECTOR(7 downto 0);
    signal processed_g : STD_LOGIC_VECTOR(7 downto 0);
    signal processed_b : STD_LOGIC_VECTOR(7 downto 0);
    signal percent     : integer:=0;

    constant clk_period : time := 10 ns;

begin

    uut: process_main
        Port map (
            clk => clk,
            reset => reset,
            r_bin => r_bin,
            g_bin => g_bin,
            b_bin => b_bin,
            mode => mode,
            processed_r => processed_r,
            processed_g => processed_g,
            processed_b => processed_b,
            percent => percent
        );

    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    stim_proc: process
        file pixel_file_in : text open read_mode is "C:\Users\AmirReza\Desktop\code\output_binary.txt";
        file pixel_file_out : text open write_mode is "C:\Users\AmirReza\Desktop\code\output_binarycopy.txt";
        variable line_content : line;
        variable output_line : line;
        variable input_string : string(1 to 24);
        variable r_value, g_value, b_value : string(1 to 8);
    begin
        reset <= '1';
        wait for clk_period;
        reset <= '0';

        
        
--        -- grayscale
--        mode <= '0';
--        while not endfile(pixel_file_in) loop
--            readline(pixel_file_in, line_content);
--            input_string := line_content(1 to 24);
--            r_value := input_string(1 to 8);
--            g_value := input_string(9 to 16);
--            b_value := input_string(17 to 24);
            
--            r_bin <= string_to_stdlogicvector(r_value);
--            g_bin <= string_to_stdlogicvector(g_value);
--            b_bin <= string_to_stdlogicvector(b_value);
            
--            wait for clk_period;
            
--            write(output_line, stdlogicvector_to_string(processed_r));
--            write(output_line, stdlogicvector_to_string(processed_g));
--            write(output_line, stdlogicvector_to_string(processed_b));
--            writeline(pixel_file_out, output_line);
--        end loop;

--        report "Test completed successfully." severity NOTE;
--        wait;
        


        
--        -- brightness
--        percent <= 91;
--        mode <= '1';
--        while not endfile(pixel_file_in) loop
--            readline(pixel_file_in, line_content);
--            input_string := line_content(1 to 24);
--            r_value := input_string(1 to 8);
--            g_value := input_string(9 to 16);
--            b_value := input_string(17 to 24);
            
--            r_bin <= string_to_stdlogicvector(r_value);
--            g_bin <= string_to_stdlogicvector(g_value);
--            b_bin <= string_to_stdlogicvector(b_value);
            
--            wait for clk_period;
            
--            write(output_line, stdlogicvector_to_string(processed_r));
--            write(output_line, stdlogicvector_to_string(processed_g));
--            write(output_line, stdlogicvector_to_string(processed_b));
--            writeline(pixel_file_out, output_line);
--        end loop;

--        report "Test completed successfully." severity NOTE;
--        wait;
        
        
        
        
        
        
        
        -- brightness
        percent <= 40;
        mode <= '1';
        while not endfile(pixel_file_in) loop
            readline(pixel_file_in, line_content);
            input_string := line_content(1 to 24);
            r_value := input_string(1 to 8);
            g_value := input_string(9 to 16);
            b_value := input_string(17 to 24);
            
            r_bin <= string_to_stdlogicvector(r_value);
            g_bin <= string_to_stdlogicvector(g_value);
            b_bin <= string_to_stdlogicvector(b_value);
            
            wait for clk_period;
            
            write(output_line, stdlogicvector_to_string(processed_r));
            write(output_line, stdlogicvector_to_string(processed_g));
            write(output_line, stdlogicvector_to_string(processed_b));
            writeline(pixel_file_out, output_line);
        end loop;

        report "Test completed successfully." severity NOTE;
        wait;        
        
        
        
        
        
        
    end process;

end Behavioral;
