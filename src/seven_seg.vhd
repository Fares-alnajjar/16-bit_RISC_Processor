library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity seven_seg is 
    generic (
        SEG_ACTIVE_LOW : boolean := true;
        DIG_ACTIVE_LOW : boolean := true
    );
    port (
        CLK : in std_logic;
        d3, d2, d1, d0 : in std_logic_vector(4 downto 0);
        seg : out std_logic_vector(6 downto 0);
        dig : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of seven_seg is 
    signal cnt : unsigned(17 downto 0) := (others => '0'); -- t = 1.31ms
    signal sym : std_logic_vector(4 downto 0);
    signal seg_i : std_logic_vector(6 downto 0);
    signal dig_i : std_logic_vector(3 downto 0);
begin
    process(CLK)
    begin
        if rising_edge(CLK) then -- f = 190.7, t = 5.24ms
            cnt <= cnt + 1;
        end if;
    end process;

    process(cnt, d3, d2, d1, d0)
    begin
    case cnt(17 downto 16) is
        when "00" => sym <= d0; dig_i <= "0001";
        when "01" => sym <= d1; dig_i <= "0010";
        when "10" => sym <= d2; dig_i <= "0100";
        when others => sym <= d3; dig_i <= "1000";
    end case;
end process;

 with sym select
    seg_i <= "0111111" when "00000", 
           "0000110" when "00001", 
           "1011011" when "00010", 
           "1001111" when "00011", 
           "1100110" when "00100", 
           "1101101" when "00101", 
           "1111101" when "00110", 
           "0000111" when "00111", 
           "1111111" when "01000", 
           "1101111" when "01001", 
           "1110111" when "01010", 
           "1111100" when "01011", 
           "0111001" when "01100",
           "1011110" when "01101", 
           "1111001" when "01110",
           "1110001" when "01111", 
           "1110011" when "10000",
           "1010000" when "10001",
           "0000000" when others; 
    seg <= (not seg_i) when SEG_ACTIVE_LOW else seg_i;
    dig <= (not dig_i) when DIG_ACTIVE_LOW else dig_i;
end architecture;
