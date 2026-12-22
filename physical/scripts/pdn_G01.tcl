
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db physical/db/G01_tapcell.odb

read_sdc constraints/router.sdc

# Connect supply and body-bias pins
foreach pin {VPWR VPB} {
    add_global_connection \
        -net VDD -pin_pattern "^${pin}$" -power
}

foreach pin {VGND VNB} {
    add_global_connection \
        -net VSS -pin_pattern "^${pin}$" -ground
}

global_connect

# Core voltage domain
set_voltage_domain \
    -name CORE \
    -power VDD \
    -ground VSS

set grid_name router_grid

define_pdn_grid \
    -name $grid_name \
    -voltage_domains CORE \
    -pins met5

# Standard-cell power rails
add_pdn_stripe \
    -grid $grid_name \
    -layer met1 \
    -width 0.48 \
    -pitch 5.44 \
    -offset 0 \
    -followpins

# Upper-level power straps
foreach {layer pitch offset} {
    met4 27.140 13.570
    met5 27.200 13.600
} {
    add_pdn_stripe \
        -grid $grid_name \
        -layer $layer \
        -width 1.60 \
        -pitch $pitch \
        -offset $offset
}

# Connect power layers through vias
foreach layers {{met1 met4} {met4 met5}} {
    add_pdn_connect \
        -grid $grid_name \
        -layers $layers
}

# Generate physical power network
pdngen

write_def physical/def/G01_pdn.def

write_db physical/db/G01_pdn.odb

puts "G01 PDN GENERATION COMPLETED"

exit
