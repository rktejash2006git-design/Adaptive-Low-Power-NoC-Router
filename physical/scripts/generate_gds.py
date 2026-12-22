import os
import pya

version = os.environ.get("VERSION", "G01")
pdk = os.environ["SKY130_PDK"]

top_name = "noc_router" if version == "V0" else "noc_router_v2"

ref = pdk + "/libs.ref/sky130_fd_sc_hd"
ktech = pdk + "/libs.tech/klayout/tech"

def_file = f"physical/def/{version}_eco_antenna_fixed.def"
gds_file = ref + "/gds/sky130_fd_sc_hd.gds"
output = f"physical/gds/{version}_final.gds"

print("================================")
print(version + " GDSII GENERATION")
print("================================")

tech = pya.Technology()
tech.load(ktech + "/sky130A.lyt")

options = tech.load_layout_options

options.lefdef_config.read_lef_with_def = False

options.lefdef_config.lef_files = [
    ref + "/techlef/sky130_fd_sc_hd__nom.tlef",
    ref + "/lef/sky130_fd_sc_hd.lef"
]

options.lefdef_config.map_file = ktech + "/sky130A.map"

layout = pya.Layout()
layout.read(def_file, options)

top = layout.cell(top_name)

if top is None:
    raise RuntimeError("Router top cell not found")

print("DEF imported successfully")
print("Top cell:", top.name)

library = pya.Layout()
library.read(gds_file)

library_names = {cell.name for cell in library.each_cell()}

replaced = 0

for cell in layout.each_cell():

    if cell.name == top_name:
        continue

    if cell.name.startswith("sky130_"):

        if cell.name not in library_names:
            raise RuntimeError(
                "Missing standard-cell GDS: " + cell.name
            )

        cell.clear()
        replaced += 1

print("Standard-cell definitions replaced:", replaced)

layout.read(gds_file)

final_layout = pya.Layout()
final_layout.dbu = layout.dbu

final_top = final_layout.create_cell(top_name)
final_top.copy_tree(layout.cell(top_name))

missing = [
    cell.name for cell in final_layout.each_cell()
    if cell.is_empty()
]

if missing:
    raise RuntimeError("Empty cells: " + str(missing))

print("Missing or empty cells:", len(missing))
print("Layout cells:", final_layout.cells())
print("Top cell:", final_top.name)
print("Bounding box (um):", final_top.dbbox())

final_layout.write(output)

print("Saved:", output)
print(version + " GDSII GENERATION COMPLETED")
