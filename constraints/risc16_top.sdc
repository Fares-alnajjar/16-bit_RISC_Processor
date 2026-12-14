create_clock -name CLK_50 -period 20.000 [get_ports {CLK_50}]

derive_clock_uncertainty

set_false_path -from [get_ports {btn[*]}]
set_false_path -to   [get_ports {seg[*] dig[*]}]