library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;



entity risc16_top is
    generic (
        BTN_ACTIVE_LOW : boolean := true
    );
    port(
        CLK_50 : in std_logic;
        btn : in std_logic_vector(3 downto 0);
        seg : out std_logic_vector(6 downto 0);
        dig : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of risc16_top is
    constant SYM_C : std_logic_vector(4 downto 0) :=  "01100"; 
    constant SYM_P : std_logic_vector(4 downto 0) :=  "10000";
    constant SYM_R : std_logic_vector(4 downto 0) :=  "10001";

    type mode_t is (M_PC, M_REG, M_FLAGS);
    signal mode : mode_t := M_PC;
    signal reg_idx : unsigned(2 downto 0) := "001";
    
    signal b_d, b_q, b_p : std_logic_vector(3 downto 0) := (others => '0');
    signal rst, step_en : std_logic := '0';
    signal dbg_sel : std_logic_vector(2 downto 0);
    signal pc_v : std_logic_vector(7 downto 0);
    signal reg_v : std_logic_vector(15 downto 0);
    signal flags_v : std_logic_vector(3 downto 0);
    signal d3, d2, d1, d0 : std_logic_vector(4 downto 0);
    signal btn_act : std_logic_vector(3 downto 0);
begin
    btn_act <= (not btn) when BTN_ACTIVE_LOW else btn;
    db0 : entity work.debounce port map (CLK => CLK_50, din => btn_act(0), dout => b_d(0));
    db1 : entity work.debounce port map (CLK => CLK_50, din => btn_act(1), dout => b_d(1));
    db2 : entity work.debounce port map (CLK => CLK_50, din => btn_act(2), dout => b_d(2));
    db3 : entity work.debounce port map (CLK => CLK_50, din => btn_act(3), dout => b_d(3));
    rst <= b_d(0) and b_d(3);
    b_p <= b_d and (not b_q);
    step_en <= b_p(0) and (not b_d(3));
    
    process (CLK_50)
    begin
        if rising_edge(CLK_50) then
            b_q <= b_d;
            if rst = '1' then 
                mode <= M_PC;
                reg_idx <= "001";
            elsif b_p(1) = '1' then
                mode <= M_PC;
            elsif b_p(2) = '1' then
                if mode = M_REG then
                    if reg_idx = "111" then reg_idx <= "001";
                    else reg_idx <= reg_idx + 1; end if;
                else mode <= M_REG;
                end if;
            elsif b_p(3) = '1' and b_d(0) = '0' then
                mode <= M_FLAGS;
            end if;
        end if;
    end process;

    dbg_sel <= std_logic_vector(reg_idx);
    core : entity work.risc16_cpu
        port map (
            CLK => CLK_50,
            rst => rst,
            step_en => step_en,
            dbg_sel => dbg_sel,
            dbg_pc => pc_v,
            dbg_reg => reg_v,
            dbg_flags => flags_v,
            halted => open
        );
    
    process (mode, dbg_sel, pc_v, reg_v, flags_v)
    begin
        case mode is 
            when M_PC => 
                d3 <= SYM_P; d2 <= SYM_C;
                d1 <= '0' & pc_v(7 downto 4); d0 <= '0' & pc_v(3 downto 0);
            when M_REG => 
                d3 <= SYM_R; d2 <= "00" & dbg_sel;
                d1 <= '0' & reg_v(7 downto 4); d0 <= '0' & reg_v(3 downto 0);
            when M_FLAGS =>
                d3 <= "0000" & flags_v(3); d2 <= "0000" & flags_v(2);
                d1 <= "0000" & flags_v(1); d0 <= "0000" & flags_v(0);
        end case;
    end process;
    u_disp : entity work.seven_seg
        port map (
            CLK => CLK_50,
            d3 => d3, 
            d2 => d2, 
            d1 => d1, 
            d0 => d0,
            seg => seg,
            dig => dig 
        );
end architecture;
