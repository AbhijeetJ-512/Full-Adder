# pnr_flow.tcl - Simplified OpenROAD physical design flow for fullAdder (Sky130 HD)
# Usage: openroad -exit scripts/pnr_flow.tcl
# Prerequisites: run synthesis (scripts/synth.ys) to produce build/synth.v
# Floorplan variables provided by config/floorplan.tcl

source config/floorplan.tcl
source config/platform.tcl
source scripts/helpers.tcl
source scripts/flow_helpers.tcl

# Override default OpenROAD helpers result_dir to top-level pnr_results
set ::result_dir "pnr_results"
if {![file exists $::result_dir]} { file mkdir $::result_dir }

# Read technology + libraries
read_libraries

# Read synthesized netlist and link
read_verilog $synth_verilog
link_design $top_module

# This small combinational example does not use timing constraints.
# If you add timing later, create scripts/constraints.sdc and uncomment:
# read_sdc scripts/constraints.sdc

# Basic thread setup
set_thread_count [cpu_count]
sta::set_thread_count 1

# Initialize floorplan
initialize_floorplan -site $site \
  -die_area $die_area \
  -core_area $core_area

# Track info (routing grid)
source $tracks_file

# Remove any synthesis buffers (not really needed for this tiny design)
remove_buffers

# Tapcells
if {[info exists tapcell_args]} { eval tapcell $tapcell_args }

# PDN generation
source $pdn_cfg
pdngen

# Global placement
foreach layer_adjustment $global_routing_layer_adjustments {
  lassign $layer_adjustment layer adjustment
  set_global_routing_layer_adjustment $layer $adjustment
}
set_routing_layers -signal $global_routing_layers -clock $global_routing_clock_layers
set_macro_extension 2

global_placement -density $global_place_density -pad_left $global_place_pad -pad_right $global_place_pad -skip_io
place_pins -hor_layers $io_placer_hor_layer -ver_layers $io_placer_ver_layer
# Routability-driven refinement
global_placement -routability_driven -density $global_place_density -pad_left $global_place_pad -pad_right $global_place_pad
write_db [make_result_file ${design}_${platform}_global_place.db]

# Parasitic estimation + basic design repair
source $layer_rc_file
set_wire_rc -signal -layer $wire_rc_layer
set_wire_rc -clock  -layer $wire_rc_layer_clk
set_dont_use $dont_use
estimate_parasitics -placement
repair_design -slew_margin $slew_margin -cap_margin $cap_margin
set_placement_padding -global -left $detail_place_pad -right $detail_place_pad
detailed_placement

# (CTS skipped: no clock tree needed for pure combinational logic)

# Detailed placement checkpoint
write_db [make_result_file ${design}_${platform}_dpl.db]
write_verilog [make_result_file ${design}_${platform}.v]

# Global route for guides
pin_access
set route_guide [make_result_file ${design}_${platform}.route_guide]
global_route -guide_file $route_guide -congestion_iterations 100
write_verilog -remove_cells $filler_cells [make_result_file ${design}_${platform}.v]

# Antenna fix after global route
repair_antennas -iterations 2
check_antennas

# Detailed routing
pin_access
detailed_route -output_drc [make_result_file "${design}_${platform}_route_drc.rpt"] -no_pin_access -verbose 0
write_db  [make_result_file ${design}_${platform}_route.db]
write_def [make_result_file ${design}_${platform}_route.def]

# Filler cells
filler_placement $filler_cells
check_placement -verbose
write_db [make_result_file ${design}_${platform}_fill.db]

# Extraction (RCX)
if { $rcx_rules_file != "" } {
  define_process_corner -ext_model_index 0 X
  extract_parasitics -ext_model_file $rcx_rules_file
  set spef_file [make_result_file ${design}_${platform}.spef]
  write_spef $spef_file
  read_spef $spef_file
} else {
  estimate_parasitics -global_routing
}

# Final reports (still mostly trivial without real timing constraints)
report_checks -path_delay min_max -format summary -digits 3
report_power -corner $power_corner
report_design_area

# Final DEF snapshot after filler & extraction (post-signoff)
set final_def [make_result_file ${design}_${platform}_final.def]
write_def $final_def
puts "Wrote final DEF: $final_def"

puts "PnR flow complete. Results (DEF/DB/SPEF) in pnr_results/"
