
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_repaired.odb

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

puts "================================"
puts "CTS STATISTICS"
puts "================================"

report_cts

detailed_placement

global_connect

check_placement -verbose

set_propagated_clock [all_clocks]

estimate_parasitics -placement

puts "================================"
puts "POST-CTS TIMING ANALYSIS"
puts "================================"

report_clock_skew

report_worst_slack -max

report_worst_slack -min

report_tns -max

puts "================================"
puts "POST-CTS ICG CHECK"
puts "================================"

set gates [get_pins */GATE]

puts "ICG enable pins found: [llength $gates]"

report_checks \
    -to $gates \
    -path_delay min_max \
    -group_path_count 5

write_def physical/def/G01_cts.def

write_db physical/db/G01_cts.odb

write_verilog physical/G01_cts.v

puts "G01 CLOCK TREE SYNTHESIS COMPLETED"

exit
