library ieee;
use ieee.std_logic_1164.all;

entity edge_detector is
    generic (
        ACTIVE_LEVEL : std_logic := '1'
    );
    port (
        clk  : in  std_logic;
        din  : in  std_logic;
        dout : out std_logic
    );
end entity;

architecture rtl of edge_detector is
    signal din_prev : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then

            if din = ACTIVE_LEVEL and din_prev /= ACTIVE_LEVEL then
                dout <= '1';
            else
                dout <= '0';
            end if;

            din_prev <= din;

        end if;
    end process;

end architecture;