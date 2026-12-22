read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_antenna_fixed.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

puts "================================"
puts "V0 PARASITIC EXTRACTION"
puts "================================"

define_process_corner -ext_model_index 0 X

extract_parasitics -ext_model_file $::env(RCX_RULES)

write_spef physical/spef/V0_extracted.spef

read_spef physical/spef/V0_extracted.spef

puts "================================"
puts "PARASITIC ANNOTATION"
puts "================================"

report_parasitic_annotation -report_unannotated

puts "================================"
puts "POST-LAYOUT SETUP TIMING"
puts "================================"

report_checks -path_delay max \
    -format full_clock_expanded -digits 4

report_worst_slack -max
report_tns -max

puts "================================"
puts "POST-LAYOUT HOLD TIMING"
puts "================================"

report_checks -path_delay min \
    -format full_clock_expanded -digits 4

report_worst_slack -min
report_tns -min

puts "================================"
puts "CLOCK TREE ANALYSIS"
puts "================================"

report_clock_skew

puts "================================"
puts "REGISTER CLOCK COVERAGE"
puts "================================"

puts "Total registers: [llength [all_registers -edge_triggered]]"

puts "Clocked registers: [llength [all_registers -clock clk -edge_triggered]]"

puts "================================"
puts "ELECTRICAL RULE CHECKS"
puts "================================"

report_check_types -max_slew -max_capacitance \
    -max_fanout -violators -digits 5

check_setup -verbose -no_clock -unconstrained_endpoints

write_db physical/db/V0_extracted.odb

puts "V0 PARASITIC EXTRACTION COMPLETED"

exit
