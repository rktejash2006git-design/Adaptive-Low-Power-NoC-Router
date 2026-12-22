read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_floorplan.odb

read_sdc constraints/router.sdc

source physical/scripts/G01_pin_locations.tcl

write_pin_placement physical/scripts/V0_pin_locations.tcl

write_db physical/db/V0_pins.odb

write_def physical/def/V0_pins.def

puts "V0 PIN PLACEMENT COMPLETED"

exit
