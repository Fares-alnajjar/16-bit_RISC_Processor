library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shifter is
  port (a   : in  std_logic_vector(15 downto 0);
        amt : in  std_logic_vector(3 downto 0);
        dir : in  std_logic;                       -- '0' = SLL, '1' = SRL (logical)
        y   : out std_logic_vector(15 downto 0));
end entity;

architecture rtl of shifter is
begin
  y <= std_logic_vector(shift_left (unsigned(a), to_integer(unsigned(amt)))) when dir = '0' else
       std_logic_vector(shift_right(unsigned(a), to_integer(unsigned(amt))));
end architecture;
