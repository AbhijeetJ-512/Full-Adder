# Full Adder (Sky130 HD) - RTL to GDS 

- Yosys (logic synthesis)
- OpenSTA (basic power / (empty) timing reporting)
- OpenROAD (floorplan, placement, routing, extraction)
- (Optional) GTKWave / any VCD viewer for simulation

> This design is purely combinational. No SDC timing constraints are applied by default. The flow shows physical implementation mechanics on a tiny circuit.

---
## Directory Structure
```
rtl/                # RTL source (full adder + half adder)
scripts/            # Flow scripts (synthesis, STA, PnR, floorplan)
sim/                # Testbench + (generated) waveform.vcd
sky130hd/           # sky130hd platform vars / LEF / LIB
config/             # Floorplan + platform wrapper (+ future constraints)
build/              # Generated synthesis + reports (created after running flow)
docs/images/        # Put screenshots / layout images here
```

## Flow Overview
1. Synthesis (Yosys) → `build/synth.v`
2. (Optional) Static timing / power (OpenSTA) → `build/reports/`
3. Physical design (OpenROAD) → DEF/LEF/SPEF in `pnr_results/`
4. Simulation (Icarus/Verilator) for functional verification (pre or post layout if SDF available)

## Running the Flow (Make Targets)
Common one-liners using the provided `Makefile`:

| Goal | Command | Key Outputs |
|------|---------|-------------|
| Synthesis | `make synth` | `build/synth.v`, `build/reports/stat.txt` |
| Power/Timing (no clocks) | `make sta` | `build/reports/power_report.txt`, `timing.txt` |
| Place & Route | `make pnr` | `pnr_results/*.def`, `.db`, `.spef` |
| GUI Full Flow | `make pnr-gui` | Interactive run, same outputs as pnr |
| View Final Layout | `make view` | Loads final or routed DEF in GUI |
| Simulation | `make sim` | `sim/tb`, `sim/waveform.vcd` |
| Waveform Viewer | `make wave` | Opens GTKWave (background) |
| Summary Snapshot | `make summary` | Prints key report lines |

Full chain (synth → sta → pnr):
```
make all
```
After a flow run you can inspect the layout:
```
make view
```
Regenerate only PnR after RTL edits:
```
make synth pnr
```
Clean intermediates:
```
make clean   # remove sim + netlist
make distclean  # plus reports + pnr_results
```

## Physical Design Stages

1. Tracks – Base routing track grid the router will later use (resource map before cells are placed).

	![Step 1 - Tracks](images/tracks.png)

2. PDN – Power Distribution Network (rails + vertical straps) defining power access and blockages before cell placement refinement.

	![Step 2 - PDN](images/pdn.png)

3. Global Placement – Coarse spreading of standard cells to minimize wirelength while honoring PDN / tapcell blockages; overlaps still allowed.

	![Step 3 - Global Placement](images/global-Placement.png)

4. Detailed Routing – Final routed design with legalized cell locations, signal wires, and vias completing connectivity.

	![Step 4 - Detailed Routing](images/detailed-routing.png)


## Acknowledgements

Feel free to fork and extend this minimal example.

---
