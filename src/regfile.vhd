library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile is 
port(

	clk : in std_logic;
	step_en : in std_logic;
	halt : in std_logic ;
	dbg_addr : in std_logic_vector(2 downto 0 );
	reset_register : in std_logic := '0';
	register_write  : in std_logic; 
	read_address1 : in std_logic_vector (2 downto 0); 
	read_address2 : in std_logic_vector (2 downto 0);
	write_address : in std_logic_vector ( 2 downto 0);
	write_data : in std_logic_vector ( 15 downto 0);
	read_data1 : out std_logic_vector (15 downto 0);
	read_data2 : out std_logic_vector (15 downto 0);
	dbg_data : out std_logic_vector (15 downto 0)

);

end regfile;

architecture behavioral of regfile is
	type register_array is array (0 to 7) of std_logic_vector(15 downto 0);
	signal registers : register_array := (others => (others => '0'));
begin
  read_data1 <= (others => '0') when read_address1 = "000" else
                registers(to_integer(unsigned(read_address1)));

  read_data2 <= (others => '0') when read_address2 = "000" else
                registers(to_integer(unsigned(read_address2)));
					 
  dbg_data   <= (others => '0') when dbg_addr = "000" else
					 registers(to_integer(unsigned(dbg_addr)));
					 
	process(clk, reset_register)
  begin
    if reset_register = '1' then
      registers <= (others => (others => '0'));
    elsif rising_edge(clk) then
      if (register_write = '1') and (write_address /= "000") and (halt = '0') and (step_en = '1') then
        registers(to_integer(unsigned(write_address))) <= write_data;
      end if;
    end if;
  end process;

end architecture behavioral;


