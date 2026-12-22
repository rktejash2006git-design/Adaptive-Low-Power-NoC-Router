
set version $::env(VERSION)

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/${version}_eco_extracted.odb

set block [ord::get_db_block]
set dbu [$block getDbUnitsPerMicron]

set total_count 0
set functional_count 0
set physical_count 0
set icg_count 0

set total_area 0.0
set functional_area 0.0
set physical_area 0.0

foreach inst [$block getInsts] {

    set master [$inst getMaster]
    set name [$master getName]

    set area [expr {
        double([$master getWidth]) *
        [$master getHeight] /
        (double($dbu) * $dbu)
    }]

    incr total_count
    set total_area [expr {$total_area + $area}]

    if {
        [string match "*__fill_*" $name] ||
        [string match "*__tapvpwrvgnd_*" $name] ||
        [string match "*__decap_*" $name]
    } {
        incr physical_count
        set physical_area [expr {$physical_area + $area}]
    } else {
        incr functional_count
        set functional_area [expr {$functional_area + $area}]
    }

    if {[string match "*__dlclkp_*" $name]} {
        incr icg_count
    }
}

puts "================================"
puts "$version FINAL PHYSICAL METRICS"
puts "================================"

puts "Total instances: $total_count"
puts "Functional and support instances: $functional_count"
puts "Physical-only instances: $physical_count"
puts "ICG cells: $icg_count"

puts [format "Total cell area: %.4f um2" $total_area]
puts [format "Functional and support cell area: %.4f um2" $functional_area]
puts [format "Physical-only cell area: %.4f um2" $physical_area]

puts "================================"
puts "FINAL ROUTING WIRELENGTH"
puts "================================"

report_wire_length -detailed_route -summary

puts "$version FINAL PHYSICAL METRICS COMPLETED"

exit
