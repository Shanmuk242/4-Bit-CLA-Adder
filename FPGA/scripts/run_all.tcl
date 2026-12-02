##=============================================================================
## run_all.tcl — one-shot batch flow for Part-III:
##   1. create/recreate the Vivado project
##   2. run both self-checking testbenches in XSim      (Part-III.1)
##   3. synth + implement + bitstream for both designs  (Part-III.2)
##
## Usage (from the fpga/ directory):
##   vivado -mode batch -source scripts/run_all.tcl
##   vivado -mode batch -source scripts/run_all.tcl -tclargs <part>
##
## NOTE: this wipes and recreates part3_vivado/ each run (-force).
##=============================================================================
set script_dir [file dirname [file normalize [info script]]]

## 1) Project
source [file join $script_dir create_project.tcl]
close_project

## 2) Behavioural verification
foreach tb {tb_cla4 tb_simd_adder8} {
    set argv [list $tb]
    set argc 1
    source [file join $script_dir run_sim.tcl]
}

## 3) Synthesis / implementation / bitstream
foreach top {top_cla4 top_simd8} {
    set argv [list $top]
    set argc 1
    source [file join $script_dir run_design.tcl]
}

puts ">> run_all complete: 2 testbenches verified, 2 bitstreams built."
