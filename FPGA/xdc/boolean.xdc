##=============================================================================
## boolean.xdc : Pin and timing constraints for top_cla4 and top_simd8
## Board : RealDigital Boolean Board (Spartan-7 XC7S50-1CSGA324C)
##
## Port mapping (identical for both top_cla4 and top_simd8):
##   clk        : 100 MHz onboard oscillator (F14)
##   led[3:0]   : User LEDs LD0..LD3 (G1, G2, F1, F2) — sum[3:0]
##   scope[7:0] : PMOD A header JA0..JA7 (B13..E12)   — oscilloscope taps
##                top_cla4  : {sum[3:0], cout, cin, 1'b0, trig}
##                top_simd8 : {sum[7:4], cout, cout_low, simd_mode, trig}
##=============================================================================

## ---- 100 MHz system clock ---------------------------------------------------
set_property -dict { PACKAGE_PIN F14  IOSTANDARD LVCMOS33 } [get_ports {clk}]
create_clock -period 10.000 -name sys_clk [get_ports {clk}]

## ---- User LEDs [3:0] (active high) ------------------------------------------
set_property -dict { PACKAGE_PIN G1   IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN G2   IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN F1   IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN F2   IOSTANDARD LVCMOS33 } [get_ports {led[3]}]

## ---- Oscilloscope taps on PMOD A (JA0..JA7) ---------------------------------
set_property -dict { PACKAGE_PIN B13  IOSTANDARD LVCMOS33 } [get_ports {scope[0]}]
set_property -dict { PACKAGE_PIN A13  IOSTANDARD LVCMOS33 } [get_ports {scope[1]}]
set_property -dict { PACKAGE_PIN B14  IOSTANDARD LVCMOS33 } [get_ports {scope[2]}]
set_property -dict { PACKAGE_PIN A14  IOSTANDARD LVCMOS33 } [get_ports {scope[3]}]
set_property -dict { PACKAGE_PIN C14  IOSTANDARD LVCMOS33 } [get_ports {scope[4]}]
set_property -dict { PACKAGE_PIN C13  IOSTANDARD LVCMOS33 } [get_ports {scope[5]}]
set_property -dict { PACKAGE_PIN D12  IOSTANDARD LVCMOS33 } [get_ports {scope[6]}]
set_property -dict { PACKAGE_PIN E12  IOSTANDARD LVCMOS33 } [get_ports {scope[7]}]

## ---- Configuration bank voltage (3.3 V VCCO) --------------------------------
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## ---- Board-level output timing (internal reg-to-reg paths checked @ 100 MHz)
set_false_path -to [get_ports {led[*] scope[*]}]
