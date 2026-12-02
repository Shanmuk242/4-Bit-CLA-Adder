// ---------------------------------------------------------------------------
// top_simd8.v
// Part-III FPGA hardware-validation top for the SIMD-reconfigurable 8-bit
// adder (two 4-bit CLA blocks + carry-gating cell — the Part-II architecture,
// built here from the Part-III behavioural modules).
//
// Board-agnostic I/O (no reset needed — registers start from INIT values):
//   clk   : board system clock (100 MHz assumed; set the period in the XDC)
//   led   : sum[3:0] (lower nibble)
//   scope : {sum[7:4], cout, cout_low, simd_mode, trig}  — oscilloscope taps
//           (scope[0] is the 763 Hz trigger, scope[7:1] the taps above)
//
// Test scenario (auto): vec[17:0] sweeps all 262,144 combinations of
// {a[7:0], simd_mode, b[7:0], cin} at ~763 Hz without bit aliasing:
//   cin       = vec[0]     — toggles every vector (0->1 with a, b held constant)
//   b         = vec[8:1]
//   simd_mode = vec[9]     — alternates 8-bit / dual 4-bit mode every 512
//                            vectors (~0.67 s), so carry-isolation events
//                            are visible on the scope within one capture.
//   a         = vec[17:10]
//
// Outputs are registered so Vivado timing reports (WNS) capture the true
// reg-to-reg critical path through simd_adder8.
// ---------------------------------------------------------------------------
`timescale 1ns/1ps

module top_simd8 (
    input  wire       clk,
    output wire [3:0] led,
    output wire [7:0] scope
);
    wire [17:0] vec;
    wire        trig;

    slow_vector_gen #(
        .VEC_W    (18),
        .TICK_DIV (17)
    ) u_stim (
        .clk  (clk),
        .vec  (vec),
        .trig (trig)
    );

    wire [7:0] a         = vec[17:10];
    wire       simd_mode = vec[9];
    wire [7:0] b         = vec[8:1];
    wire       cin       = vec[0];

    wire [7:0] sum;
    wire       cout;
    wire       cout_low;

    simd_adder8 u_dut (
        .a         (a),
        .b         (b),
        .cin       (cin),
        .simd_mode (simd_mode),
        .sum       (sum),
        .cout      (cout),
        .cout_low  (cout_low)
    );

    reg [7:0] sum_reg       = 8'b0;
    reg       cout_reg      = 1'b0;
    reg       cout_low_reg  = 1'b0;
    reg       simd_mode_reg = 1'b0;

    always @(posedge clk) begin
        sum_reg       <= sum;
        cout_reg      <= cout;
        cout_low_reg  <= cout_low;
        simd_mode_reg <= simd_mode;
    end

    assign led   = sum_reg[3:0];
    assign scope = {sum_reg[7:4], cout_reg, cout_low_reg, simd_mode_reg, trig};
endmodule
