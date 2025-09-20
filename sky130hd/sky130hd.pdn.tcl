## sky130hd.pdn.tcl - Minimal PDN spec for tiny standard-cell only design (full adder)
## This script intentionally keeps only what is required:
## 1. Map common power/ground pin variants to logical nets VDD/VSS.
## 2. Define a single voltage domain (CORE).
## 3. Create a simple two-layer (met1/met2) rail + strap style grid.
## No macros, no wide straps, no advanced mesh. Suitable for a demo cell block.

### 1) Global power/ground pin mapping
# Recognize various cell pin names and tie them to VDD / VSS logical nets.
add_global_connection -defer_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$}  -power
add_global_connection -defer_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDDPE$}
add_global_connection -defer_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDDCE$}
add_global_connection -defer_connection -net {VDD} -inst_pattern {.*} -pin_pattern {VPWR}
add_global_connection -defer_connection -net {VDD} -inst_pattern {.*} -pin_pattern {VPB}
add_global_connection -defer_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$}  -ground
add_global_connection -defer_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSSE$}
add_global_connection -defer_connection -net {VSS} -inst_pattern {.*} -pin_pattern {VGND}
add_global_connection -defer_connection -net {VSS} -inst_pattern {.*} -pin_pattern {VNB}
global_connect

### 2) Single voltage domain
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

### 3) Simple standard-cell PDN grid
# - followpins on met1 captures std-cell rails
# - a matching met2 stripe grid provides vertical connection points
# - minimal pitch is fine for such a tiny block; adjust if you scale up
define_pdn_grid -name {grid} -voltage_domains {CORE}
add_pdn_stripe -grid {grid} -layer {met1} -width {0.48} -pitch {5.44} -offset {0} -followpins
add_pdn_stripe -grid {grid} -layer {met2} -width {0.48} -pitch {5.44} -offset {0}
add_pdn_connect -grid {grid} -layers {met1 met2}

# (Removed: commented macro grid templates – not applicable here. Add back if macros introduced.)
