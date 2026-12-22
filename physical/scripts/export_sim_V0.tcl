read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_eco_extracted.odb

write_verilog physical/V0_final_sim.v \
    -remove_cells {
        sky130_fd_sc_hd__fill_1
        sky130_fd_sc_hd__fill_2
        sky130_fd_sc_hd__fill_4
        sky130_fd_sc_hd__fill_8
        sky130_fd_sc_hd__tapvpwrvgnd_1
    }

puts "V0 SIMULATION NETLIST EXPORTED"

exit
