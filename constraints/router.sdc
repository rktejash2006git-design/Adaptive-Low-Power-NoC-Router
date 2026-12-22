
create_clock -name clk -period 20.000 [get_ports clk]

set_clock_uncertainty 0.100 [get_clocks clk]

set_input_delay -clock clk 2.000 \
    [get_ports {in_data* in_valid* out_ready*}]

set_output_delay -clock clk 2.000 \
    [all_outputs]

set_case_analysis 1 [get_ports rst_n]

set_false_path -from [get_ports rst_n]
