set version $::env(VERSION)
set rate $::env(RATE)

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/${version}_sta_netlist.v

link_design noc_router_v4

read_sdc constraints/router.sdc

read_vcd -scope tb_router_traffic/dut \
    waveforms/traffic/${version}_${rate}.vcd

puts "ACTIVITY ANNOTATION COVERAGE"

report_activity_annotation

puts "POWER ANALYSIS: $version - $rate% TRAFFIC"

report_power

exit
