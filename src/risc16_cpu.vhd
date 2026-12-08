-- 16-bit single-cycle Harvard RISC CPU (datapath top level)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cpu is
  port (clk: in  std_logic;           
        halted  : out std_logic);
end entity;

architecture rtl of cpu is
begin 
     process(clk)
    begin
        if rising_edge(clk) then
            -- Your logic
        end if;
    end process;
end architecture;
