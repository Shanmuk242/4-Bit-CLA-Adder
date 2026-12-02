// Part-III: Behavioural Verilog HDL for SIMD-Reconfigurable 8-bit Adder
`timescale 1ns/1ps

module simd_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode, // 0: 8-bit mode, 1: Dual 4-bit mode
    output wire [7:0] sum,
    output wire       cout,      // Carry out of upper 4-bit block (bit 7)
    output wire       cout_low   // Carry out of lower 4-bit block (useful in dual 4-bit mode)
);
    wire c4_0;
    wire cin_1;

    // Lower 4-bit CLA (CLA0)
    cla4_comb u_cla0 (
        .a    (a[3:0]),
        .b    (b[3:0]),
        .cin  (cin),
        .sum  (sum[3:0]),
        .cout (c4_0)
    );

    // Carry-Gating Cell: simd_mode=0 -> c4_0, simd_mode=1 -> 0
    assign cin_1    = simd_mode ? 1'b0 : c4_0;
    assign cout_low = c4_0;

    // Upper 4-bit CLA (CLA1)
    cla4_comb u_cla1 (
        .a    (a[7:4]),
        .b    (b[7:4]),
        .cin  (cin_1),
        .sum  (sum[7:4]),
        .cout (cout)
    );
endmodule
