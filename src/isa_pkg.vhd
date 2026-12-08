library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package isa_pkg is
  -- Opcodes Instr[15:12]
  constant OP_RTYPE : std_logic_vector(3 downto 0) := "0000"; --stating R type operations, that use funct with it
  constant OP_ADDI  : std_logic_vector(3 downto 0) := "0001"; -- add immediate like 5
  constant OP_ANDI  : std_logic_vector(3 downto 0) := "0010"; -- and with immediate like 5 (bit mask) (convert the immediate to binary)
  constant OP_ORI   : std_logic_vector(3 downto 0) := "0011"; -- or with immediate like 5 (bit mask)  (convert the immediate to binary)
  constant OP_LD    : std_logic_vector(3 downto 0) := "0100";
  constant OP_ST    : std_logic_vector(3 downto 0) := "0101";
  constant OP_BEQ   : std_logic_vector(3 downto 0) := "0110"; --branch if equal
  constant OP_BNE   : std_logic_vector(3 downto 0) := "0111"; --branch if not equal
  constant OP_BLT   : std_logic_vector(3 downto 0) := "1000"; --branch if less than
  constant OP_JMP   : std_logic_vector(3 downto 0) := "1010";
  constant OP_JAL   : std_logic_vector(3 downto 0) := "1011";
  constant OP_JR    : std_logic_vector(3 downto 0) := "1100";
  constant OP_HLT   : std_logic_vector(3 downto 0) := "1111"; -- end program

  -- R-type Funct Instr[2:0]
  constant F_ADD : std_logic_vector(2 downto 0) := "000";
  constant F_SUB : std_logic_vector(2 downto 0) := "001";
  constant F_AND : std_logic_vector(2 downto 0) := "010";
  constant F_OR  : std_logic_vector(2 downto 0) := "011";
  constant F_XOR : std_logic_vector(2 downto 0) := "100";
  constant F_SLT : std_logic_vector(2 downto 0) := "101"; --state less than for (x<y) return 0 or 1 after subtraction
  constant F_SLL : std_logic_vector(2 downto 0) := "110"; -- shift_left
  constant F_SRL : std_logic_vector(2 downto 0) := "111"; -- shift_right

  -- ALU_Ctrl[3:0] -- control unit produce this opcodes to ALU after decoding the instructions  
  constant ALU_ADD : std_logic_vector(3 downto 0) := "0000";
  constant ALU_SUB : std_logic_vector(3 downto 0) := "0001";
  constant ALU_AND : std_logic_vector(3 downto 0) := "0010";
  constant ALU_OR  : std_logic_vector(3 downto 0) := "0011";
  constant ALU_XOR : std_logic_vector(3 downto 0) := "0100";
  constant ALU_SLT : std_logic_vector(3 downto 0) := "0101"; -- do subtration to state (less than) 
  constant ALU_SLL : std_logic_vector(3 downto 0) := "0110";
  constant ALU_SRL : std_logic_vector(3 downto 0) := "0111";

  -- Encoders (field order of the course spec: Op | Rs | Rt | Rd | Funct) -- only declaration
  function enc_r (rs, rt, rd : natural; f : std_logic_vector(2 downto 0))
    return std_logic_vector;
	 
  function enc_i (op : std_logic_vector(3 downto 0); rs, rt : natural; imm : integer)
    return std_logic_vector;
	 
  function enc_j (op : std_logic_vector(3 downto 0); addr : natural) -- addres to jump to
    return std_logic_vector;
	 
  function enc_jr (rs : natural) return std_logic_vector;
end package;

-- implementaion of the declared functions above 
-- if or="0101", rs="101" then or&rs=0101101 (concatination)
-- to_unsigned(rs,3) convert rs to unsigned binary number of width 3
-- to_signed(imm,6) convert imm to signed binary of width 6
-- natural 0,1,2,3,...
-- integer ....,-2,-1,0,1,2,....
package body isa_pkg is
  function enc_r (rs, rt, rd : natural; f : std_logic_vector(2 downto 0))
    return std_logic_vector is
  begin
    return OP_RTYPE & std_logic_vector(to_unsigned(rs,3)) & std_logic_vector(to_unsigned(rt,3))
           & std_logic_vector(to_unsigned(rd,3)) & f;
  end function;

  function enc_i (op : std_logic_vector(3 downto 0); rs, rt : natural; imm : integer)
    return std_logic_vector is
  begin
    return op & std_logic_vector(to_unsigned(rs,3)) & std_logic_vector(to_unsigned(rt,3))
           & std_logic_vector(to_signed(imm,6));
  end function;

  function enc_j (op : std_logic_vector(3 downto 0); addr : natural)
    return std_logic_vector is
  begin
    return op & std_logic_vector(to_unsigned(addr,12));
  end function;

  function enc_jr (rs : natural) return std_logic_vector is
  begin
    return OP_JR & std_logic_vector(to_unsigned(rs,3)) & "000000000";
  end function;
end package body;
