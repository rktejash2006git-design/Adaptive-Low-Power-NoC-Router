read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_eco_refreshed.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

detailed_route \
    -output_drc physical/reports/V0_eco_drc.rpt \
    -output_maze physical/reports/V0_eco_maze.log \
    -droute_end_iter 64

puts "================================"
puts "ECO PHYSICAL VERIFICATION"
puts "================================"

puts "Final routing DRC count: [detailed_route_num_drvs]"

puts "Design fully routed: [design_is_routed]"

check_antennas

report_wire_length -detailed_route -summary

write_db physical/db/V0_eco_routed.odb

write_def physical/def/V0_eco_routed.def

write_verilog physical/V0_eco_routed.v

puts "V0 ECO DETAILED ROUTING COMPLETED"

exit
