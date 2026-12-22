
set pdk $::env(SKY130_PDK)

read_lef \
    $pdk/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef

read_lef -library \
    $pdk/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/V0_sta_netlist.v

link_design noc_router

read_sdc constraints/router.sdc

initialize_floorplan \
    -die_area {0 0 400 400} \
    -core_area {10 10 390 390} \
    -site unithd

make_tracks

write_def physical/def/V0_floorplan.def

write_db physical/db/V0_floorplan.odb

puts "V0 FLOORPLAN COMPLETED"

exit
