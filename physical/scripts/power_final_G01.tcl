read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_eco_extracted.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

read_spef physical/spef/G01_eco_extracted.spef

puts "================================"
puts "POST-LAYOUT VCD ANNOTATION"
puts "================================"

read_vcd -scope tb_router_advanced/dut \
    physical/waveforms/G01_final_uniform.vcd

report_activity_annotation

puts "================================"
puts "G01 POST-LAYOUT POWER ANALYSIS"
puts "================================"

report_power -digits 6

puts "================================"
puts "FINAL TIMING VERIFICATION"
puts "================================"

report_worst_slack -max
report_worst_slack -min
report_tns -max
report_tns -min

puts "G01 POST-LAYOUT POWER ANALYSIS COMPLETED"

exit
