library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile is 
port(

	clk : in std_logic,
	reset_register : in std_logic,
	register_write  : in std_logic, -- علشان اكتب فيها جايه من بال control unit 
	read_address1 : in std_logic_vector (2 downto 0), -- ده بتاع ال R1 مثلا
	read_address2 : in std_logic_vector (2 downto 0),
	write_address : in std_logic_vector ( 2 downto 0), -- مثلا ال RDاو ال R7
	write_data : in std_logic ( 15 downto 0),
	read_data1 : out std_logic (15 downto 0),
	read_data2 : out std_logic (15 downto 0) 

);

end regfile;


