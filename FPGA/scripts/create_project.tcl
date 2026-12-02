##=============================================================================
## create_project.tcl — create the Part-III Vivado project (batch mode)
##
## Usage (from the fpga/ directory, on the lab machine):
##   vivado -mode batch -source scripts/create_project.tcl
##   vivado -mode batch -source scripts/create_project.tcl -tclargs <part>
##
##   <part> defaults to xc7s50csga324-1 (Spartan-7 XC7S50, CSG324 package).
##   For the SP701 kit use:   -tclargs xc7s50fgg676-1
##   (verify the speed grade from the marking on the chip, e.g. -1 / -2)
##
## Creates the project at  <repo>/part3_vivado/vlsi_part3.xpr  containing:
##   sources_1 : part3_verilog/cla4.v, part3_verilog/simd_adder8.v,
##               fpga/rtl/*.v                    (top_cla4 / top_simd8)
##   sim_1     : part3_verilog/tb_cla4.v, tb_simd_adder8.v
##   constrs_1 : fpga/xdc/boolean.xdc
##=============================================================================
if {$argc > 0} {
    set part [lindex $argv 0]
} else {
    set part "xc7s50csga324-1"
}

set script_dir [file dirname [file normalize [info script]]]
set fpga_dir   [file dirname $script_dir]              ;# .../VLSI_Project/fpga
set proj_root  [file dirname $fpga_dir]                ;# .../VLSI_Project
set proj_path  [file join $proj_root part3_vivado]

puts ">> Creating Vivado project for part: $part"
create_project vlsi_part3 $proj_path -part $part -force

## --- RTL (synthesis) ---
add_files -fileset sources_1 [file join $proj_root part3_verilog cla4.v]
add_files -fileset sources_1 [file join $proj_root part3_verilog simd_adder8.v]
foreach f [glob [file join $fpga_dir rtl *.v]] {
    add_files -fileset sources_1 $f
}

## --- Testbenches (simulation only) ---
add_files -fileset sim_1 [file join $proj_root part3_verilog tb_cla4.v]
add_files -fileset sim_1 [file join $proj_root part3_verilog tb_simd_adder8.v]

## --- Constraints ---
foreach f [glob [file join $fpga_dir xdc *.xdc]] {
    add_files -fileset constrs_1 $f
}

## --- Default tops (switched per run by run_design.tcl / run_sim.tcl) ---
set_property top top_cla4 [current_fileset]
update_compile_order -fileset sources_1
set_property top tb_cla4 [get_filesets sim_1]
update_compile_order -fileset sim_1

puts ">> Project created : [file join $proj_path vlsi_part3.xpr]"
puts ">> REMINDER: assign real PACKAGE_PIN values in fpga/xdc/boolean.xdc"
puts ">>           before generating a bitstream for your board."
