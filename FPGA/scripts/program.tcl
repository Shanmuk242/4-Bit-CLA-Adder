##=============================================================================
## program.tcl — program the FPGA over JTAG (batch mode)
##
## Usage:
##   vivado -mode batch -source scripts/program.tcl -tclargs <bitstream>
##   e.g.
##   vivado -mode batch -source scripts/program.tcl \
##          -tclargs ../part3_vivado/vlsi_part3.runs/impl_1/top_cla4.bit
##
## Prerequisite: the board is connected by USB (JTAG) and powered on.
##=============================================================================
if {$argc < 1} {
    puts "ERROR: usage: vivado -mode batch -source scripts/program.tcl -tclargs <bitstream>"
    exit 1
}
set bitfile [lindex $argv 0]
if {![file exists $bitfile]} {
    error "Bitstream not found: $bitfile"
}

open_hw_manager
connect_hw_server -allow_non_jtag
open_hw_target

set devs [get_hw_devices]
if {[llength $devs] == 0} {
    error "No FPGA device found over JTAG — check the USB cable and board power."
}
set dev [lindex $devs 0]
current_hw_device $dev
refresh_hw_device -update_hw_probes false $dev

set_property PROGRAM.FILE $bitfile $dev
program_hw_devices $dev
puts ">> Programmed $dev with $bitfile"

close_hw_target
disconnect_hw_server
