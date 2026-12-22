
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/G01_sta_netlist.v

link_design noc_router_v2

read_sdc constraints/router.sdc

set sta_gated_clock_checks_enabled 1

set gates [get_pins */GATE]

puts "================================"
puts "ICG ENABLE PIN COVERAGE"
puts "================================"

puts "ICG enable pins found: [llength $gates]"

if {[llength $gates] > 0} {

    report_checks \
        -to $gates \
        -path_delay min_max \
        -group_path_count 5

    set setup_count 0
    set hold_count 0

    foreach pin $gates {

        if {[llength [find_timing_paths -to $pin -path_delay max]] > 0} {
            incr setup_count
        }

        if {[llength [find_timing_paths -to $pin -path_delay min]] > 0} {
            incr hold_count
        }
    }

    puts "ICG pins with setup paths: $setup_count"
    puts "ICG pins with hold paths : $hold_count"
}

exit
