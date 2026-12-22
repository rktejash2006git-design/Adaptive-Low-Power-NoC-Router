
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_cts.odb

read_sdc constraints/router.sdc

set_propagated_clock [all_clocks]

set_wire_rc -signal -layer met2

set_wire_rc -clock -layer met3

set_routing_layers \
    -signal met1-met4 \
    -clock met2-met4

global_route \
    -guide_file physical/guides/G01_route.guide \
    -congestion_iterations 50 \
    -congestion_report_file physical/reports/G01_congestion.rpt \
    -verbose

write_def physical/def/G01_global_route.def

write_db physical/db/G01_global_route.odb

estimate_parasitics -global_routing \
    -spef_file physical/spef/G01_estimated.spef

puts "================================"
puts "GLOBAL ROUTING TIMING"
puts "================================"

report_worst_slack -max

report_worst_slack -min

report_tns -max

report_check_types \
    -max_slew \
    -max_capacitance \
    -max_fanout \
    -violators

puts "================================"
puts "POST-ROUTING CLOCK COVERAGE"
puts "================================"

puts "Total registers: [llength [all_registers -edge_triggered]]"

puts "Clocked registers: [llength [all_registers -clock clk -edge_triggered]]"

puts "ICG enable pins: [llength [get_pins */GATE]]"

puts "G01 GLOBAL ROUTING COMPLETED"

exit
