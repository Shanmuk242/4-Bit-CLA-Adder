// ---------------------------------------------------------------------------
// top_cla4.v
// Part-III FPGA hardware-validation top for the 4-bit CLA adder (Fig. 1(i)).
//
// Instantiates cla4_sync from part3_verilog/cla4.v (input registers ->
// combinational CLA -> output registers), so the implemented circuit matches
// the synchronous structure required by Fig. 1(i).
//
// Board-agnostic I/O (no reset needed — registers start from INIT values):
//   clk   : board system clock (100 MHz assumed; set the period in the XDC)
//   led   : sum[3:0]
//   scope : {sum[3:0], cout, cin, 1'b0, trig}  — oscilloscope taps
//           (scope[7:4]=sum, scope[3]=cout, scope[2]=cin, scope[1]=0,
//            scope[0]=763 Hz trigger)
//
// Test scenario (auto): the vector generator sweeps all 512 combinations of
// {a[3:0], b[3:0], cin} at ~763 Hz (full sweep every ~0.67 s). Because
// cin = vec[0], cin toggles 0->1 while a and b remain constant, so the
// worst-case carry propagation (a=1111, b=0000, cin 0->1) repeats every sweep.
// ---------------------------------------------------------------------------
`timescale 1ns/1ps

module top_cla4 (
    input  wire       clk,
    output wire [3:0] led,
    output wire [7:0] scope
);
    wire [8:0] vec;
    wire       trig;

    slow_vector_gen #(
        .VEC_W    (9),
        .TICK_DIV (17)
    ) u_stim (
        .clk  (clk),
        .vec  (vec),
        .trig (trig)
    );

    wire [3:0] a   = vec[8:5];
    wire [3:0] b   = vec[4:1];
    wire       cin = vec[0];

    wire [3:0] sum;
    wire       cout;

    cla4_sync u_dut (
        .clk  (clk),
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    assign led   = sum;
    assign scope = {sum, cout, cin, 1'b0, trig};
endmodule
