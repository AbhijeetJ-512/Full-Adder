# sta.tcl - Minimal OpenSTA script for synthesized fullAdder
# Usage: opensta -no_splash -exit scripts/sta.tcl
# Produces: build/reports/power_report.txt & timing.txt

read_liberty sky130hd/sky130hd_tt.lib
read_verilog build/synth.v

link_design fullAdder

# NOTE: No SDC constraints provided (purely combinational example).
# If you add a clock later, create constraints.sdc and add:
#   read_sdc constraints.sdc

report_power  > build/reports/power_report.txt
report_checks > build/reports/timing.txt

exit
