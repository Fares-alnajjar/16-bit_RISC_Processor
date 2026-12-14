library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.isa_pkg.all;


entity imem is
port(
	Pc_address : in std_logic_vector (5 downto 0);
	Instruction_code : out std_logic_vector (15 downto 0)

);
end imem ;



architecture behavioral of imem is
	type Rom_array is array (0 to 63) of std_logic_vector(15 downto 0); 
	
	-- constant Rom : Rom_array :=(
	-- 0 => enc_i(OP_ADDI , 0 , 1 , ),
	-- 1 => enc_i(OP_ADDI , 0 , 2 , 25),
	-- 2 => enc_i(OP_ADDI , 2 , 2 , 25),
	-- 3 => enc_r(1 , 2 , 3 , F_ADD),
	-- 4 => enc_i(OP_ST , 0 , 3 , 6),
	-- 5 => enc_i(OP_LD, 0, 4, 6),
	-- 6 => OP_HLT & x"000", 
	-- others => (others => '0')
	-- );
	

	  constant Rom : Rom_array := (
    -- 1. Loop: R2 = 4 + 3 + 2 + 1 = 10 (0x0A)
    0  => enc_i(OP_ADDI, 0, 1, 4),    -- R1 = 4 (counter)
    1  => enc_i(OP_ADDI, 0, 2, 0),    -- R2 = 0 (sum)
    2  => enc_r(2, 1, 2, F_ADD),      -- LOOP: R2 = R2 + R1
    3  => enc_i(OP_ADDI, 1, 1, -1),   -- R1 = R1 - 1
    4  => enc_i(OP_BNE, 1, 0, -3),    -- if R1 /= 0 goto 2

    -- 2. Data Memory + Subroutine Call
    5  => enc_i(OP_ST, 0, 2, 10),     -- DMEM[10] = R2 (0x0A)
    6  => enc_i(OP_LD, 0, 3, 10),     -- R3 = DMEM[10] (0x0A)
    7  => enc_j(OP_JAL, 15),          -- R7 = 8, call DOUBLE at PC=15

    -- 3. Logic, Shift & Compare
    8  => enc_i(OP_ORI,  3, 4, 5),    -- R4 = 0x14 OR 0x05  = 0x15 (21)
    9  => enc_i(OP_ANDI, 4, 5, 15),   -- R5 = 0x15 AND 0x0F = 0x05 (5)
    10 => enc_r(4, 5, 5, F_XOR),      -- R5 = 0x15 XOR 0x05 = 0x10 (16)
    11 => enc_i(OP_ADDI, 0, 1, 2),    -- R1 = 2 (shift amount)
    12 => enc_r(5, 1, 6, F_SRL),      -- R6 = 0x10 >> 2     = 0x04 (4)
    13 => enc_r(6, 2, 1, F_SLT),      -- R1 = (4 < 10) ? 1 : 0 -> 0x01

    -- 4. Branch over subroutine to HLT
    14 => enc_i(OP_BLT, 6, 2, 2),     -- if R6(4) < R2(10) goto 17 (HLT)

    -- Subroutine DOUBLE (called by JAL at PC=7)
    15 => enc_r(3, 3, 3, F_ADD),      -- R3 = R3 + R3 = 20 (0x14)
    16 => enc_jr(7),                  -- return to PC = R7 (8)

    17 => OP_HLT & x"000",            -- HLT (PC = 0x11)
    others => (others => '0')
  );
	
	
begin
	
	Instruction_code <= ROM(to_integer(unsigned(Pc_address)));

end architecture behavioral;






