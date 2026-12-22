
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/G01_sta_netlist.v

link_design noc_router_v2

read_sdc constraints/router.sdc

puts "================================"
puts "G01 SETUP TIMING ANALYSIS"
puts "================================"

report_checks -path_delay max -digits 4

report_worst_slack -max

report_tns

puts "================================"
puts "G01 HOLD TIMING ANALYSIS"
puts "================================"

report_checks -path_delay min -digits 4

report_worst_slack -min

puts "================================"
puts "G01 PRELIMINARY POWER ANALYSIS"
puts "================================"

set_power_activity -input -activity 0.1 -duty 0.5

report_power

exit
