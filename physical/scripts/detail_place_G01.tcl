
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_global_place.odb

read_sdc constraints/router.sdc

set_wire_rc -signal -layer met2

set_wire_rc -clock -layer met3

detailed_placement

puts "================================"
puts "PLACEMENT LEGALITY CHECK"
puts "================================"

check_placement -verbose

write_def physical/def/G01_detail_place.def

write_db physical/db/G01_detail_place.odb

estimate_parasitics -placement

puts "================================"
puts "DETAILED PLACEMENT TIMING"
puts "================================"

report_worst_slack -max

report_worst_slack -min

report_tns -max

report_check_types \
    -max_slew \
    -max_capacitance \
    -max_fanout \
    -violators

puts "G01 DETAILED PLACEMENT COMPLETED"

exit
