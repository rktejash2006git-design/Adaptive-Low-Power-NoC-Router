import re
import csv
from pathlib import Path

versions = ["V0", "V3", "V4", "G01", "G02"]

patterns = {
    0: "Uniform",
    1: "Hotspot",
    2: "Burst"
}

rows = []

for mode, pattern in patterns.items():

    for version in versions:

        traffic = Path(
            f"reports/advanced/{version}_mode{mode}.txt"
        ).read_text()

        power = Path(
            f"reports/advanced/{version}_mode{mode}_power.txt"
        ).read_text()

        assert "ALL ADVANCED TESTS PASSED" in traffic

        assert re.search(
            r"unannotated\s+0\b", power
        ), "Incomplete annotation"

        power_w = float(re.search(
            r"^\s*Total\s+\S+\s+\S+\s+\S+\s+(\S+)",
            power,
            re.MULTILINE
        ).group(1))

        received = int(re.search(
            r"Flits received\s*:\s*(\d+)",
            traffic
        ).group(1))

        time_ps = int(re.search(
            r"\$finish called at\s+(\d+)\s+\(1ps\)",
            traffic
        ).group(1))

        throughput = float(re.search(
            r"Injection throughput\s*:\s*([\d.]+)",
            traffic
        ).group(1))

        latency = float(re.search(
            r"Average accepted latency\s*:\s*([\d.]+)",
            traffic
        ).group(1))

        energy_pj = power_w * time_ps

        rows.append([
            version,
            pattern,
            round(power_w * 1000, 6),
            received,
            round(time_ps / 1000, 3),
            throughput,
            latency,
            round(energy_pj, 4),
            round(energy_pj / received, 4)
        ])

with open(
    "results/Advanced_workload_PPA.csv",
    "w", newline=""
) as f:

    writer = csv.writer(f)

    writer.writerow([
        "Version",
        "Traffic_pattern",
        "Power_mW",
        "Flits_received",
        "Simulation_time_ns",
        "Throughput_flits_cycle",
        "Average_latency_cycles",
        "Total_energy_pJ",
        "Energy_per_flit_pJ"
    ])

    writer.writerows(rows)

print("ADVANCED ENERGY ANALYSIS COMPLETED")
print("Saved: results/Advanced_workload_PPA.csv")
