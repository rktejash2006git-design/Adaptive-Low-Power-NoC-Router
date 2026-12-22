read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_extracted.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

puts "================================"
puts "TARGETED CELL UPSIZING"
puts "================================"

replace_cell _2687_ sky130_fd_sc_hd__mux2i_2
replace_cell _3911_ sky130_fd_sc_hd__o21ai_1

read_spef physical/spef/V0_extracted.spef

puts "================================"
puts "TRIAL MAXIMUM SLEW CHECK"
puts "================================"

report_check_types -max_slew -violators -digits 5

puts "================================"
puts "TRIAL MAXIMUM CAPACITANCE CHECK"
puts "================================"

report_check_types -max_capacitance -violators -digits 5

puts "================================"
puts "TRIAL TIMING CHECK"
puts "================================"

report_worst_slack -max
report_worst_slack -min
report_tns -max
report_tns -min

puts "V0 TRIAL ECO COMPLETED"

exit
