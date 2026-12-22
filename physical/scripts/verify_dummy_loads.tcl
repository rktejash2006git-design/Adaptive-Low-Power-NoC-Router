read_db physical/db/G01_extracted.odb

set block [ord::get_db_block]

set total 0
set unused 0
set connected 0

foreach inst [$block getInsts] {
    if {![string match "clkload*" [$inst getName]]} {
        continue
    }

    foreach iterm [$inst getITerms] {
        if {[[$iterm getMTerm] getIoType] ne "OUTPUT"} {
            continue
        }

        incr total
        set net [$iterm getNet]

        if {$net eq "NULL" || $net eq ""} {
            incr unused
        } elseif {
            [llength [$net getITerms]] == 1 &&
            [llength [$net getBTerms]] == 0
        } {
            incr unused
        } else {
            incr connected
            puts "Connected output: [$inst getName]"
        }
    }
}

puts "Total dummy load outputs: $total"
puts "Unused outputs: $unused"
puts "Connected outputs: $connected"

exit
