
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_pdn.odb

read_sdc constraints/router.sdc

set_wire_rc -signal -layer met2

set_wire_rc -clock -layer met3

global_placement -density 0.50

write_def physical/def/V0_global_place.def

write_db physical/db/V0_global_place.odb

estimate_parasitics -placement

puts "================================"
puts "PLACEMENT TIMING ANALYSIS"
puts "================================"

report_worst_slack -max

report_worst_slack -min

report_tns -max

puts "V0 GLOBAL PLACEMENT COMPLETED"

exit
