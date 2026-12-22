read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/V1_sta_netlist.v

link_design noc_router

read_sdc constraints/router.sdc

puts "================================"
puts "V1 VCD ACTIVITY IMPORT"
puts "================================"

read_vcd -scope tb_noc_router/dut waveforms/V1_gatelevel.vcd

puts "================================"
puts "ACTIVITY ANNOTATION COVERAGE"
puts "================================"

report_activity_annotation

puts "================================"
puts "V1 VCD-BASED POWER ANALYSIS"
puts "================================"

report_power

exit
