read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_eco_route_ready.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met3

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

check_placement -verbose

global_route \
    -guide_file physical/guides/G01_eco_refreshed.guide \
    -congestion_iterations 50 \
    -verbose

estimate_parasitics -global_routing

report_wire_length -global_route -summary

write_db physical/db/G01_eco_refreshed.odb

puts "G01 ECO GLOBAL ROUTING REFRESH COMPLETED"

exit
