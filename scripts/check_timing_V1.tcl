
read_liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/V1_sta_netlist.v

link_design noc_router

read_sdc constraints/router.sdc

report_clock_properties

check_setup -verbose

report_checks -unconstrained

exit
