library verilog;
use verilog.vl_types.all;
entity cpu is
    port(
        clk             : in     vl_logic;
        halted          : out    vl_logic
    );
end cpu;
