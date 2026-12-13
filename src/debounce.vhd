library ieee;
use ieee.std_logic_1164.all;

library ieee;
use ieee.std_logic_1164.all;

entity debounce is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        btn_in  : in  std_logic;
        btn_out : out std_logic
    );
end entity debounce;

architecture rtl of debounce is
begin
    btn_out <= btn_in;
end architecture rtl;