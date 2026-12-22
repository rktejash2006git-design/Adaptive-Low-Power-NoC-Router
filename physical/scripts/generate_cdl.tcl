set version $::env(VERSION)
set pdk $::env(SKY130_PDK)

read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/${version}_eco_extracted.odb

set master_cdl "$pdk/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl"

write_cdl \
    -masters [list $master_cdl] \
    -include_fillers \
    physical/lvs/${version}_reference.cdl

puts "$version REFERENCE CDL GENERATED"

exit
