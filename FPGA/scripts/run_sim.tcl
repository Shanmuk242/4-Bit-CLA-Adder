##=============================================================================
## run_sim.tcl — run one self-checking testbench in XSim (batch mode)
##
## Usage:
##   vivado -mode batch -source scripts/run_sim.tcl -tclargs <tb>
##     <tb> = tb_cla4 | tb_simd_adder8
##
## The testbenches are self-checking: look for
##   "PART-III CLA4: ALL 518 TESTS PASSED"        (tb_cla4)
##   "PART-III SIMD_ADDER8: ALL 210 TESTS PASSED" (tb_simd_adder8)
## in the console/log (Part-III.1 evidence). Waveforms: open the .wdb in the
## sim run directory with Vivado GUI, or re-run the simulation in GUI mode.
##=============================================================================
if {$argc < 1} {
    puts "ERROR: usage: vivado -mode batch -source scripts/run_sim.tcl -tclargs <tb>"
    puts "       <tb> = tb_cla4 | tb_simd_adder8"
    exit 1
}
set tb [lindex $argv 0]

set script_dir [file dirname [file normalize [info script]]]
set proj_root  [file dirname [file dirname $script_dir]]
set xpr        [file join $proj_root part3_vivado vlsi_part3.xpr]

open_project $xpr
set_property top $tb [get_filesets sim_1]
update_compile_order -fileset sim_1

launch_simulation
run all            ;# testbenches end with $finish
close_sim -force
close_project

puts ">> Simulation of $tb finished — search the log above for PASSED / FAILED."
