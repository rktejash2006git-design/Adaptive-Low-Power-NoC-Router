
set version $::env(VERSION)

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/${version}_sta_netlist.v

link_design noc_router

read_sdc constraints/router.sdc

puts "================================"
puts "$version TRAFFIC ACTIVITY IMPORT"
puts "================================"

read_vcd -scope tb_router_traffic/dut waveforms/traffic/${version}_50.vcd

puts "================================"
puts "ACTIVITY ANNOTATION COVERAGE"
puts "================================"

report_activity_annotation

puts "================================"
puts "$version POWER AT 50% TRAFFIC"
puts "================================"

report_power

exit
