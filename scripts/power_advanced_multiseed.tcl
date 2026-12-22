set seed $::env(SEED)
set version $::env(VERSION)
set mode $::env(MODE)
set top $::env(TOP)

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/${version}_sta_netlist.v

link_design $top

read_sdc constraints/router.sdc

read_vcd -scope tb_router_advanced/dut \
    waveforms/advanced/${version}_mode${mode}_seed${seed}.vcd

puts "================================"
puts "ACTIVITY ANNOTATION COVERAGE"
puts "================================"

report_activity_annotation

puts "================================"
puts "ADVANCED POWER: $version MODE $mode"
puts "================================"

report_power

exit
