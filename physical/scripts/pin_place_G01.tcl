
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_floorplan.odb

read_sdc constraints/router.sdc

place_pins \
    -hor_layers met3 \
    -ver_layers met2 \
    -corner_avoidance 5 \
    -min_distance 1.5

write_pin_placement physical/scripts/G01_pin_locations.tcl

write_def physical/def/G01_pin_placed.def

write_db physical/db/G01_pin_placed.odb

puts "G01 PIN PLACEMENT COMPLETED"

exit
