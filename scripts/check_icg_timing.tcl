
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/V1_sta_netlist.v

link_design noc_router

read_sdc constraints/router.sdc

set sta_gated_clock_checks_enabled 1

set gate_pins [get_pins -hierarchical */GATE]

puts "================================"
puts "ICG ENABLE PIN COVERAGE"
puts "================================"

puts "Gate pins found: [llength $gate_pins]"

puts "================================"
puts "ICG SETUP PATHS"
puts "================================"

report_checks -to $gate_pins -path_delay max

puts "================================"
puts "ICG HOLD PATHS"
puts "================================"

report_checks -to $gate_pins -path_delay min

puts "================================"
puts "CLOCK GATING CHECKS"
puts "================================"

report_check_types -clock_gating_setup -clock_gating_hold

exit
