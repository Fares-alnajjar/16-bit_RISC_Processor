-- Board wrapper for the Cyclone IV kit (EP4CE6E22C8N). Keys are assumed active-low.
-- Port names are what you assign in Pin Planner; edit to match your kit's keys / LEDs.
library ieee;
use ieee.std_logic_1164.all;

entity risc16_kit_top is
  generic (TICK_DIV : natural := 25000000);           -- 50 MHz / 25M = 2 Hz in run mode
  port (clk_50m    : in  std_logic;
        key_rst_n  : in  std_logic;                   -- reset
        key_step_n : in  std_logic;                   -- single-step button
        sw_run     : in  std_logic;                   -- 1 = auto-run at 2 Hz
        sw_pc      : in  std_logic;                   -- 1 = show PC, 0 = show register
        sw_sel     : in  std_logic_vector(2 downto 0);
        led        : out std_logic_vector(7 downto 0);
        led_halt   : out std_logic);
end entity;

architecture rtl of risc16_kit_top is
  signal rst_raw, step_raw, rst, step_d, step_q, step_pulse, tick, step_en : std_logic := '0';
  signal tcnt : natural range 0 to TICK_DIV := 0;
  signal pc_v : std_logic_vector(7 downto 0);
  signal reg_v : std_logic_vector(15 downto 0);
begin
  rst_raw  <= not key_rst_n;
  step_raw <= not key_step_n;

  db_rst : entity work.debounce port map (clk => clk_50m, din => rst_raw,  dout => rst);
  db_stp : entity work.debounce port map (clk => clk_50m, din => step_raw, dout => step_d);

  process (clk_50m)
  begin
    if rising_edge(clk_50m) then
      step_q <= step_d;
      if tcnt = TICK_DIV-1 then tcnt <= 0; tick <= '1';
      else tcnt <= tcnt + 1; tick <= '0';
      end if;
    end if;
  end process;

  step_pulse <= step_d and not step_q;
  step_en    <= step_pulse or (sw_run and tick);

  core : entity work.risc16_cpu
    port map (clk => clk_50m, rst => rst, step_en => step_en, dbg_sel => sw_sel,
              dbg_pc => pc_v, dbg_reg => reg_v, halted => led_halt);

  led <= pc_v when sw_pc = '1' else reg_v(7 downto 0);
end architecture;
