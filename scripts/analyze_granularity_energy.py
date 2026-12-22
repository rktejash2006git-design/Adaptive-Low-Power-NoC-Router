import re
import csv
from pathlib import Path

rates = [0, 10, 25, 50, 75, 100]
versions = ["V3", "V5", "G01", "G02"]

rows = []

for version in versions:
    for rate in rates:

        power_log = Path(
            f"reports/power/{version}_traffic_{rate}.txt"
        ).read_text()

        traffic_log = Path(
            f"reports/traffic/{version}_{rate}.txt"
        ).read_text()

        assert "ALL TRAFFIC TESTS PASSED" in traffic_log

        assert re.search(
            r"unannotated\s+0\b", power_log
        ), "Incomplete activity annotation"

        power_w = float(re.search(
            r"^\s*Total\s+\S+\s+\S+\s+\S+\s+(\S+)",
            power_log,
            re.MULTILINE
        ).group(1))

        flits = int(re.search(
            r"Flits received\s*:\s*(\d+)",
            traffic_log
        ).group(1))

        time_ps = int(re.search(
            r"\$finish called at\s+(\d+)\s+\(1ps\)",
            traffic_log
        ).group(1))

        energy_pj = power_w * time_ps

        energy_per_flit = (
            energy_pj / flits if flits else None
        )

        rows.append([
            version,
            rate,
            power_w * 1000,
            time_ps / 1000,
            flits,
            energy_pj,
            round(energy_per_flit, 4)
            if energy_per_flit is not None else "NA"
        ])

Path("results/traffic").mkdir(
    parents=True, exist_ok=True
)

with open(
    "results/traffic/Granularity_energy.csv", "w", newline=""
) as f:
    writer = csv.writer(f)

    writer.writerow([
        "Version",
        "Injection_percent",
        "Power_mW",
        "Simulation_time_ns",
        "Flits_received",
        "Total_energy_pJ",
        "Energy_per_flit_pJ"
    ])

    writer.writerows(rows)

print("ENERGY ANALYSIS COMPLETED")
print("Results saved to results/traffic/Granularity_energy.csv")
