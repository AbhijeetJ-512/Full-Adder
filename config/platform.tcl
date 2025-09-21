# config/platform.tcl - Central platform include & future constraint hook

# Sky130 HD platform variables
source sky130hd/sky130hd.vars

set ::constraints_sdc "config/constraints.sdc"
if {[file exists $::constraints_sdc]} {
  puts "Info: constraints file present -> $::constraints_sdc"
} else {
  # Silent if absent
}
