# floorplan.tcl - Define die/core area for the fullAdder design
# Adjust dimensions as needed for utilization/experimentation.

set design       "fullAdder"
set top_module   "fullAdder"
set synth_verilog "build/synth.v"

# Die area (microns)
set die_xmin 0
set die_ymin 0
set die_xmax 13
set die_ymax 13
set die_area [list $die_xmin $die_ymin $die_xmax $die_ymax]

# Core area inset by 1 micron on each side
set core_xmin 1
set core_ymin 1
set core_xmax [expr {$die_xmax - 1}]
set core_ymax [expr {$die_ymax - 1}]
set core_area [list $core_xmin $core_ymin $core_xmax $core_ymax]
