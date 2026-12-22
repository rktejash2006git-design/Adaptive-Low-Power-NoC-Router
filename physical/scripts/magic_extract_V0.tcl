drc off
gds read $::env(PROJECT_ROOT)/physical/gds/V0_final.gds
load noc_router
select top cell
extract do local
extract all
ext2spice lvs
ext2spice -o V0_extracted.spice
puts "V0 MAGIC EXTRACTION COMPLETED"
quit -noprompt
