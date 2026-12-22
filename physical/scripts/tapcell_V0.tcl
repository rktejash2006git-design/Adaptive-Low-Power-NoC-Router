
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_pins.odb

read_sdc constraints/router.sdc

tapcell \
    -distance 14 \
    -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1

write_def physical/def/V0_tapcell.def

write_db physical/db/V0_tapcell.odb

puts "V0 TAPCELL INSERTION COMPLETED"

exit
