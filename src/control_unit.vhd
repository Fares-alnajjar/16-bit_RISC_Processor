-- Hardwired control: unified decoder + concurrent branch / next-PC logic
library ieee;
use ieee.std_logic_1164.all;
use work.isa_pkg.all;

entity control_unit is 
	port(
		op : in std_logic_vector(3 downto 0);
		funct : in std_logic_vector(2 downto 0);
		Z, N, V: in std_logic;
		reg_dst, alu_src, mem_to_reg, pc_src : out std_logic_vector(1 downto 0);
		reg_write, mem_read, mem_write, halt, br_taken_out, br_jmp_taken : out std_logic;
		alu_ctrl : out std_logic_vector(3 downto 0)
	);
end entity;

architecture rtl of control_unit is
	signal branch_op, jump_op, pc_src_i : std_logic_vector(1 downto 0);
	signal br_taken : std_logic;

begin
	process (op, funct)
	begin
    reg_dst    <= "00";
    alu_src    <= "00";
    mem_to_reg <= "00";
    reg_write  <= '0';
    mem_read   <= '0';
    mem_write  <= '0';
    halt       <= '0';
    alu_ctrl   <= ALU_ADD;
    branch_op  <= "00";
    jump_op    <= "00";
	 
	 case op is
		when OP_RTYPE =>
			reg_dst <= "01";
			reg_write <= '1';
			alu_ctrl <= '0' & funct;
			
		when OP_ADDI =>
			alu_src <= "01";
			reg_write <= '1';
			
		when OP_ANDI => 
		alu_src <= "10";
		reg_write <= '1';
		alu_ctrl <= ALU_AND;
		
		when op_ORI => 
			alu_src <= "10";
			reg_write <= '1';
			alu_ctrl <= ALU_OR;
			
		when OP_LD => 
			alu_src <= "01";
			mem_to_reg <= "01";
			reg_write <= '1';
			mem_read <= '1';
	 
		when OP_ST =>
			alu_src <= "01";
			mem_write <= '1';
			
		when OP_BEQ => 
			alu_ctrl <= ALU_SUB;
			branch_op <= "01";
		
		when OP_BNE =>
			alu_ctrl <= ALU_SUB;
			branch_op <= "10";
			
		when OP_BLT => 
			alu_ctrl <= ALU_SUB;
			branch_op <= "11";
		
		when OP_JMP =>
         jump_op <= "01";
		  
		when OP_JAL =>
         reg_dst    <= "10";
         mem_to_reg <= "10";
			reg_write  <= '1';
			jump_op    <= "01";

      when OP_JR =>
			jump_op <= "10";

      when OP_HLT =>
			halt <= '1';
		 when others =>
			null;
			
		end case;
	end process;
	
	br_taken <= '1' when (branch_op = "01" and Z = '1') or
								(branch_op = "10" and Z = '0') or
								(branch_op = "11" and (N xor V) = '1')
								else '0';
								
	pc_src_i <= "11" when jump_op = "10" 
					else "10" when jump_op = "01"
					else "01" when br_taken = '1'
					else "00";
					
	pc_src <= pc_src_i;
	br_taken_out <= br_taken;
	br_jmp_taken <= '1' when pc_src_i /= "00" else '0';
	
end architecture rtl;
	