read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_cts.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met3

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

global_route \
    -guide_file physical/guides/V0_route.guide \
    -congestion_iterations 50 \
    -congestion_report_file physical/reports/V0_congestion.rpt \
    -verbose

estimate_parasitics -global_routing \
    -spef_file physical/spef/V0_estimated.spef

report_worst_slack -max
report_worst_slack -min
report_tns -max

write_db physical/db/V0_global_route.odb
write_def physical/def/V0_global_route.def

puts "V0 GLOBAL ROUTING COMPLETED"

exit
