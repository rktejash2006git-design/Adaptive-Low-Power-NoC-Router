drc off
gds read $::env(PROJECT_ROOT)/physical/gds/G01_final.gds
load noc_router_v2
select top cell
extract do local
extract all
ext2spice lvs
ext2spice -o G01_extracted.spice
puts "G01 MAGIC EXTRACTION COMPLETED"
quit -noprompt
