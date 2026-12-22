
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/G01_sta_netlist.v

link_design noc_router_v2

read_sdc constraints/router.sdc

puts "================================"
puts "REGISTER CLOCK COVERAGE"
puts "================================"

set total_regs [llength [all_registers -edge_triggered]]

set clocked_regs [llength [all_registers -clock clk -edge_triggered]]

puts "Total registers   : $total_regs"
puts "Clocked registers : $clocked_regs"
puts "Unclocked registers : [expr {$total_regs - $clocked_regs}]"

check_setup -verbose -no_clock -unconstrained_endpoints

puts "================================"
puts "CLOCK GATING TIMING CHECKS"
puts "================================"

report_check_types -clock_gating_setup -clock_gating_hold

exit
