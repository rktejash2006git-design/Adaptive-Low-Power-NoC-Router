read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib
read_db physical/db/G01_eco_routed.odb
read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met3

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

puts "PRE-REPAIR ANTENNA CHECK"
check_antennas

remove_fillers

set_placement_padding -global -left 0 -right 0

repair_antennas sky130_fd_sc_hd__diode_2 -iterations 1

filler_placement {
    sky130_fd_sc_hd__fill_8
    sky130_fd_sc_hd__fill_4
    sky130_fd_sc_hd__fill_2
    sky130_fd_sc_hd__fill_1
}

global_connect
check_placement -verbose

detailed_route \
    -output_drc physical/reports/G01_eco_antenna_fixed_drc.rpt \
    -output_maze physical/reports/G01_eco_antenna_fixed_maze.log \
    -droute_end_iter 64

puts "POST-REPAIR ANTENNA CHECK"
check_antennas

puts "Final routing DRC count: [detailed_route_num_drvs]"
puts "Design fully routed: [design_is_routed]"

write_db physical/db/G01_eco_antenna_fixed.odb
write_def physical/def/G01_eco_antenna_fixed.def
write_verilog physical/G01_eco_antenna_fixed.v

puts "G01 ECO ANTENNA REPAIR COMPLETED"

exit
