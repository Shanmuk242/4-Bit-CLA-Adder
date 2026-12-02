##=============================================================================
## run_design.tcl — synthesize + implement + bitstream for one top module
##
## Usage:
##   vivado -mode batch -source scripts/run_design.tcl -tclargs <top>
##     <top> = top_cla4 | top_simd8
##
## May also be sourced from run_all.tcl while a project is already open.
## Outputs:
##   bitstream : part3_vivado/vlsi_part3.runs/impl_1/<top>.bit
##   reports   : fpga/reports/<top>_timing_summary.rpt
##               fpga/reports/<top>_utilization.rpt
##=============================================================================
if {$argc < 1} {
    puts "ERROR: usage: vivado -mode batch -source scripts/run_design.tcl -tclargs <top>"
    puts "       <top> = top_cla4 | top_simd8"
    exit 1
}
set top [lindex $argv 0]

set script_dir [file dirname [file normalize [info script]]]
set proj_root  [file dirname [file dirname $script_dir]]
set xpr        [file join $proj_root part3_vivado vlsi_part3.xpr]
set rpt_dir    [file join $proj_root fpga reports]
file mkdir $rpt_dir

## Open the project unless one is already in memory (run_all.tcl case)
if {[catch {current_project}]} {
    open_project $xpr
}

puts ">> Building $top ..."
set_property top $top [current_fileset]
update_compile_order -fileset sources_1

## --- Synthesis ---
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
    error "Synthesis FAILED for $top — see part3_vivado/vlsi_part3.runs/synth_1/runme.log"
}

## --- Implementation through bitstream ---
reset_run impl_1
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "Implementation/bitstream FAILED for $top — most likely unconstrained\
I/O (UCIO-1): assign real PACKAGE_PIN values in fpga/xdc/boolean.xdc.\
See part3_vivado/vlsi_part3.runs/impl_1/runme.log"
}

set bitfile [file join [get_property DIRECTORY [get_runs impl_1]] $top.bit]
if {![file exists $bitfile]} {
    error "Bitstream not produced: $bitfile"
}

## Preserve bitstream outside impl_1 so subsequent runs (e.g. run_all.tcl) do not wipe it
set bit_dir [file join $proj_root fpga bitstreams]
file mkdir $bit_dir
set saved_bit [file join $bit_dir ${top}.bit]
file copy -force $bitfile $saved_bit

## --- Reports (Part-III.2 evidence for the report) ---
open_run impl_1
report_timing_summary -file [file join $rpt_dir ${top}_timing_summary.rpt]
report_utilization    -file [file join $rpt_dir ${top}_utilization.rpt]
set wns [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
close_project

puts ">> $top : worst setup slack (WNS) = $wns ns"
puts ">> $top : bitstream              = $saved_bit"
puts ">> $top : reports                = $rpt_dir"
