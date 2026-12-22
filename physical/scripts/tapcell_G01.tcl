
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_pin_placed.odb

read_sdc constraints/router.sdc

tapcell \
    -distance 14 \
    -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1

write_def physical/def/G01_tapcell.def

write_db physical/db/G01_tapcell.odb

puts "G01 TAPCELL INSERTION COMPLETED"

exit
