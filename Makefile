# Makefile - Convenience targets for Full Adder Sky130 flow
# Usage examples:
#   make synth        # Run Yosys synthesis
#   make sta          # Run OpenSTA power/timing (after synth)
#   make pnr          # Run OpenROAD PnR (after synth)
#   make sim          # Compile & run simulation (VCD dump)
#   make all          # synth + sta + pnr
#   make summary      # Print quick report snapshot
#   make clean        # Remove generated run artifacts (keep reports if desired)
#   make distclean    # Deep clean (removes everything generated)
#   make pnr-gui      # Run PnR flow inside GUI (interactive)
#   make view         # Open GUI to view final routed design

# Tool commands
YOSYS     ?= yosys
OPENSTA   ?= sta
OPENROAD  ?= openroad
IVERILOG  ?= iverilog
VVP       ?= vvp
GTKWAVE   ?= gtkwave

# Directories & scripts
SCRIPT_DIR   := scripts
RTL_DIR      := rtl
SIM_DIR      := sim
BUILD_DIR    := build
REPORT_DIR   := $(BUILD_DIR)/reports
RESULTS_DIR  := pnr_results

# Derived artifact filenames
ROUTE_DEF := $(RESULTS_DIR)/fullAdder_sky130hd_route-tcl.def
FINAL_DEF := $(RESULTS_DIR)/fullAdder_sky130hd_final-tcl.def

SYNTH_SCRIPT := $(SCRIPT_DIR)/synth.ys
STA_SCRIPT   := $(SCRIPT_DIR)/sta.tcl
PNR_SCRIPT   := $(SCRIPT_DIR)/pnr_flow.tcl
TESTBENCH    := $(SIM_DIR)/testbench.v
SIM_OUT      := $(SIM_DIR)/tb
NETLIST      := $(BUILD_DIR)/synth.v

POWER_RPT    := $(REPORT_DIR)/power_report.txt
STAT_RPT     := $(REPORT_DIR)/stat.txt
TIMING_RPT   := $(REPORT_DIR)/timing.txt
VCD_FILE     := $(SIM_DIR)/waveform.vcd

.DEFAULT_GOAL := help

.PHONY: help
help:
	@echo "Available targets:"
	@echo "  make synth     - Run Yosys synthesis (produces $(NETLIST))"
	@echo "  make sta       - Run OpenSTA power/timing (needs synth)"
	@echo "  make pnr       - Run OpenROAD PnR (needs synth)"
	@echo "  make sim       - Build & run Icarus simulation (produces $(VCD_FILE))"
	@echo "  make summary   - Show quick report snapshot"
	@echo "  make all       - synth + sta + pnr"
	@echo "  make pnr-gui   - Launch OpenROAD GUI and run flow script"
	@echo "  make clean     - Remove intermediate build + sim outputs"
	@echo "  make distclean - Full cleanup including reports & PnR results"
	@echo "Override tools: make YOSYS=path/to/yosys synth"

# Ensure directories exist
$(REPORT_DIR):
	@mkdir -p $(REPORT_DIR)

# --------------- Synthesis / STA / PnR ---------------

.PHONY: synth
synth: $(NETLIST)
	@echo "[SYNTH] Netlist ready: $(NETLIST)"
	
$(NETLIST): $(SYNTH_SCRIPT) $(RTL_DIR)/*.v | $(REPORT_DIR)
	@echo "[SYNTH] Running Yosys..."
	@mkdir -p $(BUILD_DIR) $(REPORT_DIR)
	@$(YOSYS)  $(SYNTH_SCRIPT)

.PHONY: sta
sta: $(NETLIST) | $(REPORT_DIR)
	@echo "[STA ] Running OpenSTA..."
	@$(OPENSTA) -no_splash -exit $(STA_SCRIPT)
	@echo "[STA ] Reports: $(POWER_RPT), $(TIMING_RPT)"

.PHONY: pnr
pnr: $(NETLIST)
	@echo "[PNR ] Running OpenROAD PnR flow..."
	@$(OPENROAD) -exit $(PNR_SCRIPT)
	@echo "[PNR ] Results directory: $(RESULTS_DIR)"

# --------------- Simulation ---------------

$(SIM_OUT): $(TESTBENCH) $(RTL_DIR)/*.v
	@echo "[SIM ] Building testbench executable..."
	@$(IVERILOG) -o $(SIM_OUT) $(TESTBENCH) $(RTL_DIR)/*.v

.PHONY: sim
sim: $(SIM_OUT)
	@echo "[SIM ] Running... (VCD -> $(VCD_FILE))"
	@./$(SIM_OUT) >/dev/null
	@test -f $(VCD_FILE) && echo "[SIM ] VCD generated: $(VCD_FILE)" || echo "[SIM ] Warning: VCD not found"

# --------------- GUI (OpenROAD) ---------------

.PHONY: wave
wave: $(VCD_FILE)
	@$(GTKWAVE) $(VCD_FILE) &>/dev/null &
	@echo "Opened GTKWave (background)."

.PHONY: all
all: synth sta pnr

# --------------- Reporting ---------------

.PHONY: summary
summary:
	@echo "=== SUMMARY ==="
	@if [ -f $(STAT_RPT) ]; then echo "[stat]"; grep -E "Number of cells|Chip area" $(STAT_RPT); else echo "stat report missing"; fi
	@if [ -f $(POWER_RPT) ]; then echo "\n[power]"; head -n 8 $(POWER_RPT); else echo "power report missing"; fi
	@if [ -f $(TIMING_RPT) ]; then echo "\n[timing]"; head -n 5 $(TIMING_RPT); else echo "timing report missing"; fi
	@if [ -d $(RESULTS_DIR) ]; then echo "\n[results dir]"; ls -1 $(RESULTS_DIR) | sed 's/^/  /'; fi
	@echo "================"

.PHONY: view
view:
	@echo "[OPENROAD][GUI] Viewing final routed design..."
	@$(OPENROAD) -gui scripts/view_design.tcl

.PHONY: pnr-gui
pnr-gui: $(NETLIST)
	@echo "[OPENROAD][GUI] Running PnR in GUI..."
	@$(OPENROAD) -gui $(PNR_SCRIPT)

# --------------- Cleaning ---------------

.PHONY: clean
clean:
	@echo "[CLEAN] Removing reports and results"
	@rm -rf $(SIM_OUT) $(VCD_FILE) $(RESULTS_DIR) $(BUILD_DIR)
