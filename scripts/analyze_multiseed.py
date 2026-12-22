import re
import csv
import statistics as stats
from pathlib import Path

versions = ["V0", "V3", "G01", "G02"]
seeds = [12345, 54321, 2026]

patterns = {
    0: "Uniform",
    1: "Hotspot",
    2: "Burst"
}

records = {}

def extract(pattern, text):
    match = re.search(pattern, text, re.MULTILINE)

    if not match:
        raise ValueError(f"Missing measurement: {pattern}")

    return float(match.group(1))

for mode, pattern in patterns.items():
    for seed in seeds:
        for version in versions:

            name = f"{version}_mode{mode}"

            if seed != 12345:
                name += f"_seed{seed}"

            traffic = Path(
                f"reports/advanced/{name}.txt"
            ).read_text()

            power = Path(
                f"reports/advanced/{name}_power.txt"
            ).read_text()

            assert "ALL ADVANCED TESTS PASSED" in traffic
            assert re.search(r"unannotated\s+0\b", power)

            power_w = extract(
                r"^\s*Total\s+\S+\s+\S+\s+\S+\s+(\S+)",
                power
            )

            offered = extract(
                r"Flits offered\s*:\s*(\d+)", traffic
            )

            received = extract(
                r"Flits received\s*:\s*(\d+)", traffic
            )

            time_ps = extract(
                r"\$finish called at\s+(\d+)\s+\(1ps\)",
                traffic
            )

            latency = extract(
                r"Average accepted latency\s*:\s*([\d.]+)",
                traffic
            )

            throughput = extract(
                r"Injection throughput\s*:\s*([\d.]+)",
                traffic
            )

            assert offered == received

            records[version, mode, seed] = {
                "power": power_w * 1000,
                "energy": power_w * time_ps / received,
                "latency": latency,
                "throughput": throughput,
                "flits": received
            }

# Check equal delivered workloads for each seed and mode
for mode in patterns:
    for seed in seeds:

        counts = {
            records[v, mode, seed]["flits"]
            for v in versions
        }

        assert len(counts) == 1, "Workload mismatch"

rows = []

for mode, pattern in patterns.items():

    print("\n================================")
    print(pattern.upper())
    print("================================")

    for version in versions:

        data = [
            records[version, mode, seed]
            for seed in seeds
        ]

        powers = [d["power"] for d in data]
        energies = [d["energy"] for d in data]
        latencies = [d["latency"] for d in data]
        throughputs = [d["throughput"] for d in data]

        savings = [
            100 * (
                1 - records[version, mode, seed]["energy"]
                / records["V0", mode, seed]["energy"]
            )
            for seed in seeds
        ]

        row = [
            version,
            pattern,
            len(seeds),
            round(stats.mean(powers), 6),
            round(stats.stdev(powers), 6),
            round(stats.mean(energies), 6),
            round(stats.stdev(energies), 6),
            round(stats.mean(latencies), 6),
            round(stats.mean(throughputs), 6),
            round(stats.mean(savings), 4)
        ]

        rows.append(row)

        print(f"\n{version}")

        print(
            f"Power  : {stats.mean(powers):.4f}"
            f" +/- {stats.stdev(powers):.4f} mW"
        )

        print(
            f"Energy : {stats.mean(energies):.4f}"
            f" +/- {stats.stdev(energies):.4f} pJ/flit"
        )

        print(f"Energy savings: {stats.mean(savings):.2f}%")

with open(
    "results/Multiseed_statistical_analysis.csv",
    "w", newline=""
) as f:

    writer = csv.writer(f)

    writer.writerow([
        "Version",
        "Pattern",
        "Seeds",
        "Mean_power_mW",
        "Std_power_mW",
        "Mean_energy_pJ_flit",
        "Std_energy_pJ_flit",
        "Mean_latency_cycles",
        "Mean_throughput",
        "Mean_energy_savings_percent"
    ])

    writer.writerows(rows)

print("\nSTATISTICAL ANALYSIS COMPLETED")

