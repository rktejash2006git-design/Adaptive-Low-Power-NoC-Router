read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_route_ready_tied.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_routing_layers -signal met1-met4 -clock met2-met4

detailed_route \
    -output_drc physical/reports/V0_drc.rpt \
    -output_maze physical/reports/V0_maze.log \
    -droute_end_iter 64

write_def physical/def/V0_routed.def
write_db physical/db/V0_routed.odb
write_verilog physical/V0_routed.v

report_wire_length -detailed_route -summary

check_antennas

puts "V0 DETAILED ROUTING COMPLETED"

exit
