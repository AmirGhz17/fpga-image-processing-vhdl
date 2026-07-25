library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity process_main is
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
end process_main;

architecture Behavioral of process_main is
    signal Addvalue : STD_LOGIC_VECTOR(7 downto 0) := "00000000";
    type state_type is (Brightness,Grayscale);
    signal state : state_type;

begin
    process(clk, reset)
        variable r_int, g_int, b_int : integer;
        variable sum_r, sum_g, sum_b : integer;
        variable gray_val            : integer; 
    begin
        if reset = '1' then
            processed_r <= (others => '0');
            processed_g <= (others => '0');
            processed_b <= (others => '0');
        elsif rising_edge(clk) then

            if mode = '0' then 
                state <= Grayscale;
            end if;
            
            if mode = '1' then
                state <= Brightness;
            end if;
            
            case state is
                when Grayscale =>
                    r_int := to_integer(unsigned(r_bin));
                    g_int := to_integer(unsigned(g_bin));
                    b_int := to_integer(unsigned(b_bin));    
                    gray_val := integer(((r_int * 30) + (g_int * 59) + (b_int * 11)) / 100);
                    processed_r <= std_logic_vector(to_unsigned(gray_val, 8));
                    processed_g <= std_logic_vector(to_unsigned(gray_val, 8));
                    processed_b <= std_logic_vector(to_unsigned(gray_val, 8));
                when Brightness => 
                    r_int := to_integer(unsigned(r_bin));
                    g_int := to_integer(unsigned(g_bin));
                    b_int := to_integer(unsigned(b_bin));
                    if percent > 90 then
                        Addvalue <= "00110000";                 
                    elsif percent > 80 then
                        Addvalue <= "00011111";                 
                    elsif percent > 70 then
                        Addvalue <= "00011100";            
                     elsif percent > 60 then
                        Addvalue <= "00010000";                    
                     elsif percent > 50 then
                        Addvalue <= "00001111";                
                     elsif percent > 40 then
                        Addvalue <= "00001110";                  
                     elsif percent > 30 then
                        Addvalue <= "00001100";               
                     elsif percent > 20 then
                        Addvalue <= "00001000";             
                     elsif percent > 10 then
                        Addvalue <= "00000001";   
                      end if;  

                    sum_r := r_int + to_integer(unsigned(Addvalue));
                    sum_g := g_int + to_integer(unsigned(Addvalue));
                    sum_b := b_int + to_integer(unsigned(Addvalue));

                    if sum_r > 255 then sum_r := 255; end if;
                    if sum_g > 255 then sum_g := 255; end if;
                    if sum_b > 255 then sum_b := 255; end if;
                    
                    processed_r <= std_logic_vector(to_unsigned(sum_r, 8));
                    processed_g <= std_logic_vector(to_unsigned(sum_g, 8));
                    processed_b <= std_logic_vector(to_unsigned(sum_b, 8));
 
                when others =>
                    processed_r <= (others => '0');
                    processed_g <= (others => '0');
                    processed_b <= (others => '0');
            end case;
        end if;
    end process;
end Behavioral;
