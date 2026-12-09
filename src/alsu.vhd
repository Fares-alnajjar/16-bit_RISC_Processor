-- 16-bit ALSU: arithmetic, logic, SLT and shifts, with combinational flags Z N V C
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.isa_pkg.all;

entity alsu is
  port (a, b : in  std_logic_vector(15 downto 0);
        ctrl : in  std_logic_vector(3 downto 0);
        y    : out std_logic_vector(15 downto 0);
        z, n, v, c : out std_logic);
end entity;

architecture rtl of alsu is
  signal sum17, diff17 : unsigned(16 downto 0);
  signal sh_y, res     : std_logic_vector(15 downto 0);
  signal v_add, v_sub, slt_bit : std_logic;
begin
  su : entity work.shifter
    port map (a => a, amt => b(3 downto 0), dir => ctrl(0), y => sh_y);

  sum17  <= unsigned('0' & a) + unsigned('0' & b);
  diff17 <= unsigned('0' & a) - unsigned('0' & b);

  v_add   <= (not (a(15) xor b(15))) and (a(15) xor sum17(15));
  v_sub   <= (a(15) xor b(15))       and (a(15) xor diff17(15));
  slt_bit <= diff17(15) xor v_sub;            -- a < b (signed), from the subtraction

  process (a, b, ctrl, sum17, diff17, sh_y, slt_bit)
  begin
    case ctrl is
      when ALU_ADD => res <= std_logic_vector(sum17(15 downto 0));
      when ALU_SUB => res <= std_logic_vector(diff17(15 downto 0));
      when ALU_AND => res <= a and b;
      when ALU_OR  => res <= a or b;
      when ALU_XOR => res <= a xor b;
      when ALU_SLT => res <= (15 downto 1 => '0') & slt_bit;
      when ALU_SLL | ALU_SRL => res <= sh_y;
      when others  => res <= (others => '0');
    end case;
  end process;

  y <= res;
  z <= '1' when res = x"0000" else '0';
  n <= res(15);
  c <= sum17(16)  when ctrl = ALU_ADD else
       diff17(16) when ctrl = ALU_SUB else '0';
  v <= v_add when ctrl = ALU_ADD else
       v_sub when ctrl = ALU_SUB else '0';
end architecture;
