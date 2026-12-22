# Adaptive low-power NoC router

**SKY130 HD · 5 ports · 32-bit flits · 50 MHz**  
[Results](#workload-results) · [Layouts](#physical-implementation) · [Run a test](#run-a-test) · [Verification](#verification-scope)

How much energy can a router save when its input buffers are idle or lightly loaded? This project compares two routed implementations of the same five-port interface. **V0** is the baseline. **G01** combines FIFO bypass with fine-grained clock gating using 70 integrated clock-gating cells.

Under uniform traffic, G01 delivered the same 2,566 flits as V0 while reducing estimated energy per flit from **84.98 to 15.06 pJ**. Average latency after acceptance fell by almost one cycle. Under hotspot traffic, both designs averaged about 38 cycles, even as G01 reduced estimated power by 84.08%.

![Paired power bars for V0 and G01. Estimated reductions range from 82.27% for uniform traffic to 88.19% for burst traffic.](docs/noc/power.png)

## Workload results

Each pair reads **V0 → G01**. Throughput measures injection in flits per cycle. Latency measures cycles from acceptance to delivery.

| Traffic | Flits received per design | Injection throughput | Mean latency | Energy per flit (pJ) | Energy saved |
|---|---:|---:|---:|---:|---:|
| Uniform | 2,566 | 1.2820 → 1.2830 | 2.8488 → 1.8811 | 84.98 → 15.06 | 82.28% |
| Hotspot | 2,566 | 0.9605 → 0.9610 | 38.1087 → 38.0440 | 107.64 → 17.13 | 84.08% |
| Burst | 1,271 | 0.6345 → 0.6355 | 2.5932 → 1.5964 | 159.81 → 18.85 | 88.20% |

The burst workload produced the largest relative energy saving. It also delivered fewer flits over roughly the same elapsed time as the uniform test. This explains why G01's lowest average power coincided with its highest energy per delivered flit.

**Method.** The reported runs used a 25% injection setting, 20% backpressure and seed 12345. All six functional gate-level tests passed. Power analysis used switching activity from VCD files and extracted SPEF parasitics at the typical corner (1.8 V, 25 °C). All six activity reports showed zero unannotated pins.

Energy per flit (pJ) = average power (mW) × simulation duration (ns) ÷ received flits. Each design uses its own simulation duration. These single-seed estimates describe the tested workloads. The comparison measures the combined design changes and cannot isolate the contribution of clock gating alone.

[Post-layout CSV](results/Postlayout_V0_G01_comparison.csv) · [Energy calculation](scripts/analyze_postlayout.py) · [Workload testbench](tb/tb_router_advanced.sv)

## Router architecture

North, south, east, west and local inputs each have an eight-entry FIFO. Together they hold 1,280 data bits. Deterministic XY routing selects the requested output, then round-robin arbitration resolves competing requests. The adaptive features manage buffering and switching activity. The route itself follows XY.

```mermaid
flowchart LR
  I[Five inputs] --> F[Input FIFOs]
  I -. G01 bypass .-> S[Input selection]
  F --> S
  S --> R[XY route requests]
  R --> A[Round-robin arbiters]
  A -->|Grants| X[Crossbar]
  S -->|Flit data| X
  X --> O[Five outputs]
  O -->|Backpressure| A
```

The diagram shows the logical data and control paths. See the [RTL](rtl/), [baseline snapshot](versions/V0_baseline/rtl/) and synthesis scripts for [V0](scripts/synth_V0_sky130.ys) and [G01](scripts/synth_G01_sky130.ys).

## Physical implementation

| V0 · baseline | G01 · bypass and clock gating |
|:---:|:---:|
| ![V0 routed layout in KLayout](docs/noc/V0.png) | ![G01 routed layout in KLayout](docs/noc/G01.png) |
| [V0 GDSII](physical/gds/V0_final.gds) | [G01 GDSII](physical/gds/G01_final.gds) |

Both layouts use a 400 × 400 µm die. Functional and support cells occupy **17.91% less area** in G01. The die footprint stays at 0.16 mm². G01 gives up 0.53 ns of setup margin and still meets the 20 ns clock constraint at the analyzed corner.

| Post-route metric | V0 | G01 |
|---|---:|---:|
| Functional and support cell area (µm²) | 64,126.50 | 52,642.99 |
| Integrated clock-gating cells | 0 | 70 |
| Worst setup slack (ns) | +9.03 | +8.50 |
| Worst hold slack (ns) | +0.37 | +0.38 |
| Setup / hold total negative slack (ns) | 0 / 0 | 0 / 0 |
| Detailed routing violations | 0 | 0 |

## Run a test

With Icarus Verilog installed, run the baseline directed test from the repository root. This test uses the archived RTL and requires no PDK.

```bash
mkdir -p waveforms
iverilog -g2012 -o /tmp/noc-v0-test versions/V0_baseline/rtl/*.v versions/V0_baseline/tb/tb_noc_router.v
vvp /tmp/noc-v0-test
```

To regenerate the power figure, install Matplotlib in your Python environment and run `python3 scripts/plot_noc_power.py`. It reads the checked-in CSV. Rebuilding the underlying estimates requires the physical flow and workload simulations.

### Rebuild the G01 uniform workload

Set `SKY130_PDK` to the matching sky130A installation. The original PDK revision was `8afc8346a57fe1ab7934ba5a6056ea8b43078e71`.

```bash
export SKY130_VERILOG="${SKY130_PDK:?Set SKY130_PDK first}/libs.ref/sky130_fd_sc_hd/verilog"
mkdir -p physical/sim physical/waveforms
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY= -DDUT_MODULE=noc_router_v2 \
  -s tb_router_advanced -o physical/sim/G01_final_sim \
  "$SKY130_VERILOG/primitives.v" "$SKY130_VERILOG/sky130_fd_sc_hd.v" \
  physical/G01_final_sim.v tb/tb_router_advanced.sv
vvp physical/sim/G01_final_sim +MODE=0 +RATE=25 +STALL=20 +SEED=12345 \
  +VCD=physical/waveforms/G01_final_uniform.vcd
```

The recorded run delivered 2,566 flits with a mean accepted latency of 1.8811 cycles. This is a functional simulation. Timing was evaluated separately using static timing analysis.

### Implementation flow

| Stage | Tools and entry points |
|---|---|
| Simulation and synthesis | Icarus Verilog, Yosys · [testbenches](tb/) and [scripts](scripts/) |
| Timing and physical design | OpenSTA, OpenROAD · [constraints](constraints/) and [physical scripts](physical/scripts/) |
| Layout export and inspection | KLayout · [GDS generator](physical/scripts/generate_gds.py) |
| Layout extraction | Magic 8.3.718 · [V0](physical/scripts/magic_extract_V0.tcl) and [G01](physical/scripts/magic_extract_G01.tcl) |
| Connectivity comparison | Netgen 1.5.337 · [V0 report](physical/lvs/V0_native_LVS_report.txt) and [G01 report](physical/lvs/G01_native_LVS_report.txt) |

The physical flow was run in stages on Ubuntu under WSL. Rebuilding it requires local tool and PDK paths, the SKY130 HD Liberty library, and regeneration of intermediate databases. The repository omits those databases and large waveforms.

## Verification scope

- **Geometry.** KLayout returned zero markers for both designs in the BEOL and adapted FEOL runs. The FEOL deck skipped VPP checks when the corresponding marker layer was empty. See the [DRC databases](physical/drc/).
- **Connectivity.** Netgen reported a unique match for both Magic-extracted layouts against references built from the routed CDL and native SKY130 SPICE cells. Four primitive models were placeholders on both sides. Their internal definitions were outside the comparison.
- **Limits.** The results cover the stated design checks and nominal timing corner. They do not establish multi-corner closure, foundry signoff or measured silicon performance.

---

RK Tejash · Electronics and Communication Engineering · SRM Institute of Science and Technology
