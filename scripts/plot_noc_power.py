"""Run with Python 3 and matplotlib. Reads the project's post-layout CSV."""
from pathlib import Path
import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
root = Path(__file__).resolve().parents[1]
with (root / "results/Postlayout_V0_G01_comparison.csv").open() as f:
    data = list(csv.DictReader(f))
fig = plt.figure(figsize=(11, 4.35), facecolor="#0c1b2b")
def label(x, y, string, size, color="#f5f7fc", weight="normal", align="left"):
    fig.text(x,y,string,fontsize=size,color=color,weight=weight,va="center",ha=align)
label(.045,.885,"Post-layout power by traffic pattern",19,weight="bold")
for x,c,t in [(.68,"#9bb1d1","V0 baseline"),(.82,"#47dfbb","G01 gated")]:
    label(x,.885,"■",13,c)
    label(x+.022,.885,t,10)
ax=fig.add_axes([.18,.16,.58,.6])
ax.set(xlim=(0,6),ylim=(-.5,2.5))
ax.axis("off")
for j in range(7):
    ax.axvline(j,color="#23384d",lw=.8,zorder=0)
    label(.18+.58*j/6,.108,str(j),9,"#acc2d5",align="center")
label(.18,.05,"Average power (mW)",9,"#acc2d5")
label(.946,.79,"REDUCTION",9,"#acc2d5","bold","right")
for i,row in enumerate(data):
    y=2-i
    label(.045,.26+.2*y,row["Traffic_pattern"],12,weight="bold")
    for version,dy,color in [("V0",.155,"#9bb1d1"),("G01",-.155,"#47dfbb")]:
        value=float(row[version+"_power_mW"])
        ax.barh(y+dy,value,.22,color=color)
        ax.text(value+.08,y+dy,f"{value:.3f}",va="center",color=color,fontsize=10,weight="bold")
    label(.946,.26+.2*y,f'{float(row["Power_reduction_percent"]):.2f}%',16,"#47dfbb","bold","right")
out=root/"docs/noc/power.png"
out.parent.mkdir(parents=True, exist_ok=True)
fig.savefig(out,dpi=180)
