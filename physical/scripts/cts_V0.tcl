read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/V0_repaired.odb

read_sdc constraints/router.sdc

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met3

clock_tree_synthesis \
    -root_buf sky130_fd_sc_hd__clkbuf_4 \
    -buf_list {
        sky130_fd_sc_hd__clkbuf_1
        sky130_fd_sc_hd__clkbuf_2
        sky130_fd_sc_hd__clkbuf_4
    } \
    -sink_clustering_enable \
    -balance_levels

report_cts

detailed_placement
global_connect
check_placement -verbose

set_propagated_clock [all_clocks]

estimate_parasitics -placement

report_clock_skew

report_worst_slack -max
report_worst_slack -min
report_tns -max

puts "Total registers: [llength [all_registers -edge_triggered]]"

puts "Clocked registers: [llength [all_registers -clock clk -edge_triggered]]"

write_db physical/db/V0_cts.odb
write_def physical/def/V0_cts.def

puts "V0 CLOCK TREE SYNTHESIS COMPLETED"

exit
