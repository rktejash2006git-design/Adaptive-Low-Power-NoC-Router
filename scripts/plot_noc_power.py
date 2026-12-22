from pathlib import Path
import csv
import numpy as np
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator

root = Path(__file__).resolve().parents[1]

with (root / "results/Postlayout_V0_G01_comparison.csv").open() as f:
    rows = list(csv.DictReader(f))

names = [r["Traffic_pattern"] for r in rows]
v0 = np.array([float(r["V0_power_mW"]) for r in rows])
g01 = np.array([float(r["G01_power_mW"]) for r in rows])

reduction = 100 * (1 - g01 / v0)
x = np.arange(len(rows))

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 11
})

fig, ax = plt.subplots(
    figsize=(8, 4.8),
    facecolor="white"
)

fig.subplots_adjust(
    left=0.115,
    right=0.96,
    top=0.78,
    bottom=0.18
)

fig.text(
    0.06, 0.94,
    "Post-layout power consumption",
    fontsize=17,
    weight="bold",
    va="top"
)

baseline = ax.bar(
    x - 0.18, v0, 0.32,
    color="#414141",
    edgecolor="black",
    label="V0 baseline"
)

optimized = ax.bar(
    x + 0.18, g01, 0.32,
    color="white",
    edgecolor="black",
    hatch="////",
    label="G01 optimized"
)

for bars in (baseline, optimized):
    ax.bar_label(
        bars, fmt="%.3f",
        padding=4, fontsize=10
    )

for i, r in enumerate(reduction):
    ax.text(
        i, 6.35,
        f"−{r:.2f}%",
        ha="center",
        fontsize=11,
        weight="bold"
    )

ax.set(
    xticks=x,
    xticklabels=names,
    ylabel="Average power (mW)",
    ylim=(0, 7)
)

ax.yaxis.set_major_locator(MultipleLocator(1))
ax.grid(axis="y", color="#e4e4e4", lw=0.6)
ax.set_axisbelow(True)

ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

ax.legend(
    loc="upper right",
    bbox_to_anchor=(1, 1.17),
    ncol=2,
    frameon=False,
    fontsize=10
)

fig.text(
    0.06, 0.025,
    "SKY130 · 50 MHz · VCD + SPEF power estimate",
    fontsize=9,
    color="#64748b"
)

output = root / "docs/noc/power.png"
output.parent.mkdir(parents=True, exist_ok=True)

fig.savefig(output, dpi=300, facecolor="white")
plt.close(fig)

print("Research-paper chart generated successfully")
print(output)
