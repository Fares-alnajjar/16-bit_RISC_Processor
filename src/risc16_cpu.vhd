-- 16-bit single-cycle Harvard RISC CPU (datapath top level)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity risc16_cpu is
  port (clk, rst, step_en : in  std_logic;           -- step_en = clock enable (1 instr per pulse)
        dbg_sel : in  std_logic_vector(2 downto 0); -- selecting the register 
        dbg_pc  : out std_logic_vector(7 downto 0); -- showing the pc
        dbg_reg : out std_logic_vector(15 downto 0); -- showing the reg contenet 
        halted  : out std_logic;
		  dbg_flags : out std_logic_vector(3 downto 0) -- Z N V C flags 
		 ); -- ending program
end entity;

architecture rtl of risc16_cpu is
  signal pc, pc_plus1, br_target, next_pc : std_logic_vector(7 downto 0) := (others => '0'); -- pc signals 
  signal instr, sext, zext, rd1, rd2, alu_b, alu_y, dmem_rd, wb_data : std_logic_vector(15 downto 0);
  signal wa : std_logic_vector(2 downto 0); -- write address
  signal reg_dst, alu_src, mem_to_reg, pcsrc : std_logic_vector(1 downto 0); -- 4 MUXs
  signal alu_ctrl : std_logic_vector(3 downto 0); -- signals from control unit that opertaes the ALU
  signal reg_write, mem_read, mem_write, halt : std_logic; --
  signal z, n, v, c : std_logic; -- flags
  signal flags_reg : std_logic_vector(3 downto 0) := (others=>'0'); -- initialize sync flags with zero
begin
  --  PC and next-PC logic
  pc_plus1  <= std_logic_vector(unsigned(pc) + 1);
  br_target <= std_logic_vector(unsigned(pc_plus1) + unsigned(sext(7 downto 0)));
  with pcsrc select
    next_pc <= pc_plus1             when "00",
               br_target            when "01",
               instr(7 downto 0)    when "10",
               rd1(7 downto 0)      when others;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        pc <= (others => '0');
		flags_reg <= (others => '0');-- reset flags also
      elsif step_en = '1' and halt = '0' then
        pc <= next_pc;
	   flags_reg <= z &n &v &c; -- making flags sync
      end if;
    end if;
  end process;

  -- Instruction memory (PC[5:0])
  imem_i : entity work.imem port map (Pc_address => pc(5 downto 0), 
  Instruction_code => instr);

  -- Control unit
  ctrl : entity work.control_unit
    port map (
	           op => instr(15 downto 12), 
	           funct => instr(2 downto 0),
	           Z => z, N => n, V => v,
				  
              reg_dst => reg_dst, 
				  alu_src => alu_src,
				  mem_to_reg => mem_to_reg,
				  
              reg_write => reg_write,
				  mem_read => mem_read,
				  mem_write => mem_write,
              halt => halt,
				  
              br_taken_out => open, 
				  br_jmp_taken => open,
				  
				  pc_src => pcsrc,
				  alu_ctrl => alu_ctrl);

  -- Register file; MUX 1 = RegDst
  with reg_dst select
    wa <= instr(8 downto 6) when "00",             -- Rt (I-type)
          instr(5 downto 3) when "01",             -- Rd (R-type)
          "111"             when others;           -- R7 (JAL)

  rf : entity work.regfile
    port map (clk => clk,
	           step_en => step_en,--	Enables register operations
             reset_register => rst,
	           register_write  => reg_write, 
	           halt => halt,
              read_address1 => instr(11 downto 9), 
				  read_address2 => instr(8 downto 6),
				  write_address => wa, 
				  write_data => wb_data,
              read_data1 => rd1, 
				  read_data2 => rd2,
				  dbg_addr => dbg_sel,
				  dbg_data => dbg_reg); 

  --  ALSU; MUX 2 = ALUSrc
  sext <= std_logic_vector(resize(signed(instr(5 downto 0)), 16));
  zext <= "0000000000" & instr(5 downto 0);
  
  with alu_src select
    alu_b <= rd2  when "00",
             sext when "01",
             zext when others;

  alsu_i : entity work.alsu
    port map (
	 a => rd1,
	 b => alu_b,
	 ctrl => alu_ctrl,
	 y => alu_y,
	 z => z, n => n, v => v, c => c);

  -- Data memory; MUX 3 = MemToReg
  dm : entity work.dmem
    port map (
	           clk => clk,
	           step_en => step_en, 
	           memory_read => mem_read,
	           memory_write => mem_write,
              address_alu => alu_y(5 downto 0), 
				  write_data => rd2,
				  read_data_from_Ram => dmem_rd);

  with mem_to_reg select
    wb_data <= alu_y            when "00",
               dmem_rd          when "01", -- used for load
               x"00" & pc_plus1 when others;       -- PC+1 (JAL link)
                -- x"00" represent 8 zeros in hexa -> 8 zeros + 8 pc bits = 16 in reg 7
  dbg_pc <= pc;
  halted <= halt;
 -- dbg_flags <= z & n & v & c;
  dbg_flags <= flags_reg;
end architecture;
