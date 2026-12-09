-- Data memory, 64 x 16, asynchronous read, synchronous write
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dmem is 
port(
	clk : in std_logic;
	address_alu : in std_logic_vector(15 downto 0);
	write_data : in std_logic_vector(15 downto 0);
	memory_write : in std_logic;
	memory_read : in std_logic;
	read_data_from_Ram : out std_logic_vector (15 downto 0)
);

end dmem;

