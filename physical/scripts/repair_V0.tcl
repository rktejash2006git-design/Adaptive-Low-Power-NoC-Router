read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db $::env(V0_PLACED_DB)

read_sdc constraints/router.sdc

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met3

estimate_parasitics -placement

repair_design -max_utilization 55 -match_cell_footprint

detailed_placement
global_connect
check_placement -verbose

estimate_parasitics -placement

report_worst_slack -max
report_worst_slack -min
report_tns -max

report_check_types -max_slew -max_capacitance \
    -max_fanout -violators

report_floating_nets -verbose

write_db physical/db/V0_repaired.odb
write_def physical/def/V0_repaired.def

puts "V0 PRE-CTS REPAIR COMPLETED"

exit
