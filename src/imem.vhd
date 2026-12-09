library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.isa_pkg.all;


entity imem is
port(
	Pc_address : in std_logic_vector (15 downto 0);
	Instruction_code : out std_logic_vector (15 downto 0)

);
end imem ;



architecture behavioral of imem is
	type Rom_array is array (0 to 63) of std_logic_vector(15 downto 0); 
	
	constant Rom : Rom_array :=(
	0 => enc_i(OP_ADDI , 0 , 1 , 30),
	1 => enc_i(OP_ADDI , 0 , 2 , 50),
	2 => enc_r(1 , 2 , 3 , F_ADD),
	3 => enc_i(OP_ST , 0 , 3 , 6),
	4 => enc_i(OP_LD, 0, 4, 6),
	others => (others => '0')
	
	);
	
	
	
	
begin
	
	Instruction_code <= ROM(to_integer(unsigned(Pc_address(5 downto 0))));

end architecture behavioral;






