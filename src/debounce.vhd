library ieee;
use ieee.std_logic_1164.all;

entity debounce is
  generic (N : natural := 1000000);                  -- 20 ms at 50 MHz
  port (
  clk,
  din : in std_logic;
  dout : out std_logic);
end entity;

architecture rtl of debounce is
  signal s0, s1, q : std_logic := '0';
  signal cnt : natural range 0 to N := 0;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      s0 <= din; s1 <= s0;
      if s1 = q then cnt <= 0;
      elsif cnt = N-1 then q <= s1; cnt <= 0;
      else cnt <= cnt + 1;
      end if;
    end if;
  end process;
  dout <= q;
end architecture;
