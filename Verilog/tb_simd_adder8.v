// Part-III: Self-Checking Testbench for SIMD-Reconfigurable 8-bit Adder
`timescale 1ns/1ps

module tb_simd_adder8;
    reg  [7:0] a, b;
    reg        cin;
    reg        simd_mode;
    wire [7:0] sum;
    wire       cout;
    wire       cout_low;

    integer errors = 0;
    integer i;
    reg [8:0] exp_8bit;
    reg [4:0] exp_lo, exp_hi;

    simd_adder8 dut (
        .a         (a),
        .b         (b),
        .cin       (cin),
        .simd_mode (simd_mode),
        .sum       (sum),
        .cout      (cout),
        .cout_low  (cout_low)
    );

    task check_vec;
        input [7:0] ta, tb;
        input       tcin;
        input       tmode;
        begin
            a         = ta;
            b         = tb;
            cin       = tcin;
            simd_mode = tmode;
            #5;
            if (tmode == 1'b0) begin
                exp_8bit = ta + tb + tcin;
                if ({cout, sum} !== exp_8bit) begin
                    $display("ERROR [8-bit] a=%h b=%h cin=%b -> got %b_%h, exp %h",
                             ta, tb, tcin, cout, sum, exp_8bit);
                    errors = errors + 1;
                end
            end else begin
                exp_lo = ta[3:0] + tb[3:0] + tcin;
                exp_hi = ta[7:4] + tb[7:4]; // cin_1 forced to 0
                if ({cout_low, sum[3:0]} !== exp_lo || {cout, sum[7:4]} !== exp_hi) begin
                    $display("ERROR [Dual-4] a=%h b=%h cin=%b -> got hi=%b_%h lo=%b_%h",
                             ta, tb, tcin, cout, sum[7:4], cout_low, sum[3:0]);
                    errors = errors + 1;
                end
            end
            #5;
        end
    endtask

    initial begin
        $dumpfile("simd_adder8.vcd");
        $dumpvars(0, tb_simd_adder8);

        // Mode 0 (8-bit Mode) Directed Vectors
        check_vec(8'h00, 8'h00, 1'b0, 1'b0);
        check_vec(8'hFF, 8'h00, 1'b0, 1'b0);
        check_vec(8'hFF, 8'h00, 1'b1, 1'b0); // Worst-case 8-bit carry propagation -> 0x100
        check_vec(8'h0F, 8'h01, 1'b0, 1'b0); // Carry across nibble boundary -> 0x010
        check_vec(8'hAA, 8'h55, 1'b1, 1'b0); // 0xAA + 0x55 + 1 = 0x100
        check_vec(8'hFF, 8'hFF, 1'b1, 1'b0); // Max 0x1FF

        // Mode 1 (Dual 4-bit Mode) Directed Vectors (verify inter-nibble carry isolation)
        check_vec(8'h0F, 8'h01, 1'b0, 1'b1); // lo=0 (cout_low=1), hi=0 (no carry bleed!)
        check_vec(8'hFF, 8'h00, 1'b1, 1'b1); // lo=0 (cout_low=1), hi=F (cout=0)
        check_vec(8'h75, 8'h83, 1'b1, 1'b1); // lo=5+3+1=9, hi=7+8=F (independent INT4 lanes)
        check_vec(8'hFF, 8'hFF, 1'b1, 1'b1); // lo=F (c=1), hi=E (c=1)

        // Random sweep across both modes (200 vectors)
        for (i = 0; i < 200; i = i + 1) begin
            check_vec($random, $random, i[0], i[1]);
        end

        if (errors == 0)
            $display("PART-III SIMD_ADDER8: ALL 210 TESTS PASSED (0 errors)");
        else
            $display("PART-III SIMD_ADDER8: FAILED with %0d errors", errors);
        $finish;
    end
endmodule
