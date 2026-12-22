import csv
import re
from pathlib import Path

results = []

for pattern in ["uniform", "hotspot", "burst"]:
    data = {}

    for version in ["V0", "G01"]:
        test = Path(
            f"physical/logs/{version}_final_{pattern}_test.log"
        ).read_text()

        power = Path(
            f"physical/logs/{version}_final_{pattern}_power.log"
        ).read_text()

        assert "ALL ADVANCED TESTS PASSED" in test
        assert re.search(r"^unannotated\s+0\s*$", power, re.M)

        watts = float(
            re.search(r"^Total\s+(.+)$", power, re.M)
            .group(1).split()[3]
        )

        flits = int(re.search(
            r"Flits received\s*:\s*(\d+)", test
        ).group(1))

        finish = re.search(
            r"\$finish called at\s+(\d+)\s+\((\d+)ps\)",
            test
        )

        time_ps = int(finish.group(1)) * int(finish.group(2))
        energy_pj = watts * time_ps

        data[version] = {
            "power_mW": watts * 1000,
            "time_ns": time_ps / 1000,
            "flits": flits,
            "energy_pJ": energy_pj,
            "energy_per_flit": energy_pj / flits
        }

    v0 = data["V0"]
    g01 = data["G01"]

    assert v0["flits"] == g01["flits"]

    power_saving = 100 * (
        1 - g01["power_mW"] / v0["power_mW"]
    )

    energy_saving = 100 * (
        1 - g01["energy_per_flit"] / v0["energy_per_flit"]
    )

    results.append([
        pattern.capitalize(),
        round(v0["power_mW"], 6),
        round(g01["power_mW"], 6),
        round(power_saving, 4),
        v0["time_ns"],
        g01["time_ns"],
        v0["flits"],
        round(v0["energy_per_flit"], 6),
        round(g01["energy_per_flit"], 6),
        round(energy_saving, 4)
    ])

output = Path("results/Postlayout_V0_G01_comparison.csv")
output.parent.mkdir(exist_ok=True)

with output.open("w", newline="") as f:
    writer = csv.writer(f)

    writer.writerow([
        "Traffic_pattern",
        "V0_power_mW",
        "G01_power_mW",
        "Power_reduction_percent",
        "V0_simulation_time_ns",
        "G01_simulation_time_ns",
        "Flits_received",
        "V0_energy_per_flit_pJ",
        "G01_energy_per_flit_pJ",
        "Energy_reduction_percent"
    ])

    writer.writerows(results)

print("POST-LAYOUT ENERGY ANALYSIS COMPLETED")
print("Saved:", output)
