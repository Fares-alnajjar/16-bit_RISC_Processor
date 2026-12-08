library verilog;
use verilog.vl_types.all;
entity cpu_vlg_check_tst is
    port(
        halted          : in     vl_logic;
        sampler_rx      : in     vl_logic
    );
end cpu_vlg_check_tst;
