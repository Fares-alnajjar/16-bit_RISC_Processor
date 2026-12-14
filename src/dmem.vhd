library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dmem is 
port(
	clk : in std_logic;
	step_en : in  std_logic; 
	address_alu : in std_logic_vector(5 downto 0);
	write_data : in std_logic_vector(15 downto 0);
	memory_write : in std_logic;
	memory_read : in std_logic;
	read_data_from_Ram : out std_logic_vector (15 downto 0)
);

end dmem;

architecture behavioral of dmem is
	type RAM_array is array (0 to 63) of std_logic_vector(15 downto 0) ;
	signal RAM : RAM_array := (others => (others => '0'));

	
	
	
begin 
	read_data_from_Ram <= RAM(to_integer(unsigned(address_alu))) when memory_read = '1'
                        else (others => '0');
	
	

process(clk)
  begin
    if rising_edge(clk) then
       if (step_en = '1') and (memory_write = '1') then
        RAM(to_integer(unsigned(address_alu))) <= write_data;
      end if;
    end if;
  end process;

end architecture behavioral;









