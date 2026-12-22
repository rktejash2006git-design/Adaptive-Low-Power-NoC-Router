
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_detail_place.odb

read_sdc constraints/router.sdc

set_wire_rc -signal -layer met2

set_wire_rc -clock -layer met3

estimate_parasitics -placement

puts "================================"
puts "FLOATING NET CHECK BEFORE REPAIR"
puts "================================"

report_floating_nets -verbose

# Preserve integrated clock-gating instances
set gate_names {}

foreach pin [get_pins */GATE] {
    set name [get_full_name $pin]
    regsub {/GATE$} $name {} name
    lappend gate_names $name
}

set gate_cells [get_cells $gate_names]

puts "Protected ICG cells: [llength $gate_cells]"

set_dont_touch $gate_cells

# Repair electrical violations
repair_design \
    -max_utilization 55 \
    -match_cell_footprint

# Remove temporary protection after repair
unset_dont_touch $gate_cells

# Legalize newly inserted buffers and resized cells
detailed_placement

global_connect

check_placement -verbose

estimate_parasitics -placement

puts "================================"
puts "POST-REPAIR TIMING"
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
puts "POST-REPAIR FLOATING NET CHECK"
puts "================================"

report_floating_nets -verbose

puts "ICG enable pins remaining: [llength [get_pins */GATE]]"

write_def physical/def/G01_repaired.def

write_db physical/db/G01_repaired.odb

write_verilog physical/G01_repaired.v

puts "G01 PRE-CTS REPAIR COMPLETED"

exit
