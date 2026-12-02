// Part-III: Behavioural Verilog HDL for Synchronous 4-bit CLA Adder (Fig. 1(i))
`timescale 1ns/1ps

module cla4_comb (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [3:0] p, g;
    wire [4:0] c;

    assign c[0] = cin;

    // Propagate and Generate
    assign p = a ^ b;
    assign g = a & b;

    // Carry Look-Ahead logic (expanded in terms of p, g, c0)
    assign c[1] = g[0] | (p[0] & c[0]);
    assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
    assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c[0]);
    assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0])
                       | (p[3] & p[2] & p[1] & p[0] & c[0]);

    // Sum and Carry-out
    assign sum  = p ^ c[3:0];
    assign cout = c[4];
endmodule

module cla4_sync (
    input  wire       clk,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output reg  [3:0] sum,
    output reg        cout
);
    reg  [3:0] a_reg, b_reg;
    reg        cin_reg;
    wire [3:0] sum_comb;
    wire       cout_comb;

    // Input registers
    always @(posedge clk) begin
        a_reg   <= a;
        b_reg   <= b;
        cin_reg <= cin;
    end

    // Combinational 4-bit CLA
    cla4_comb u_cla4 (
        .a    (a_reg),
        .b    (b_reg),
        .cin  (cin_reg),
        .sum  (sum_comb),
        .cout (cout_comb)
    );

    // Output registers
    always @(posedge clk) begin
        sum  <= sum_comb;
        cout <= cout_comb;
    end
endmodule
