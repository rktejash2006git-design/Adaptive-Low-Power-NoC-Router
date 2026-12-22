read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_route_ready_tied.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_routing_layers -signal met1-met4 -clock met2-met4

detailed_route \
    -output_drc physical/reports/G01_drc.rpt \
    -output_maze physical/reports/G01_maze.log \
    -droute_end_iter 64

write_def physical/def/G01_routed.def
write_db physical/db/G01_routed.odb
write_verilog physical/G01_routed.v

report_wire_length -detailed_route -summary

check_antennas

puts "G01 DETAILED ROUTING COMPLETED"

exit
