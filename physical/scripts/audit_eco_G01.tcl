read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_eco_extracted.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

read_spef physical/spef/G01_eco_extracted.spef

puts "================================"
puts "UNANNOTATED PARASITICS"
puts "================================"

report_parasitic_annotation -report_unannotated

puts "================================"
puts "MAXIMUM TRANSITION VIOLATIONS"
puts "================================"

report_check_types -max_slew -violators -digits 5

puts "================================"
puts "MAXIMUM CAPACITANCE VIOLATIONS"
puts "================================"

report_check_types -max_capacitance -violators -digits 5

puts "================================"
puts "MAXIMUM FANOUT VIOLATIONS"
puts "================================"

report_check_types -max_fanout -violators

puts "================================"
puts "FLOATING NET CHECK"
puts "================================"

report_floating_nets -verbose

puts "================================"
puts "CLOCK GATING ANALYSIS"
puts "================================"

set gates [get_pins */GATE]

puts "ICG enable pins: [llength $gates]"

report_checks -to $gates \
    -path_delay min_max \
    -group_path_count 5 \
    -digits 4

puts "G01 POST-LAYOUT AUDIT COMPLETED"

exit
