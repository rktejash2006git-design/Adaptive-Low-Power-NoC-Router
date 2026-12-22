
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_global_route.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_wire_rc -signal -layer met2

set_wire_rc -clock -layer met3

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

global_route

puts "================================"
puts "ANTENNA REPAIR"
puts "================================"

repair_antennas \
    sky130_fd_sc_hd__diode_2 \
    -iterations 3

detailed_placement

puts "================================"
puts "FILLER CELL INSERTION"
puts "================================"

filler_placement {
    sky130_fd_sc_hd__fill_8
    sky130_fd_sc_hd__fill_4
    sky130_fd_sc_hd__fill_2
    sky130_fd_sc_hd__fill_1
}

global_connect

check_placement -verbose

global_route \
    -guide_file physical/guides/G01_final.guide

write_db physical/db/G01_route_ready.odb

write_def physical/def/G01_route_ready.def

puts "G01 ROUTING PREPARATION COMPLETED"

exit
