// Part-III: Self-Checking Testbench for Synchronous 4-bit CLA Adder
`timescale 1ns/1ps

module tb_cla4;
    reg        clk;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    integer errors = 0;
    integer i, j, k;
    reg [4:0] expected_pipe1;

    cla4_sync dut (
        .clk  (clk),
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    initial clk = 0;
    always #5 clk = ~clk; // 100 MHz (T = 10ns)

    task apply_and_check;
        input [3:0] ta, tb;
        input       tcin;
        begin
            a   = ta;
            b   = tb;
            cin = tcin;
            @(posedge clk);
            #1;
            if ({cout, sum} !== expected_pipe1) begin
                $display("ERROR at t=%0t: got %b_%b, expected %b", $time, cout, sum, expected_pipe1);
                errors = errors + 1;
            end
            expected_pipe1 = ta + tb + tcin;
        end
    endtask

    initial begin
        $dumpfile("cla4.vcd");
        $dumpvars(0, tb_cla4);

        a = 0; b = 0; cin = 0;
        expected_pipe1 = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Directed corner cases
        apply_and_check(4'b0000, 4'b0000, 1'b0); // 0 + 0 + 0 = 0
        apply_and_check(4'b0101, 4'b0011, 1'b0); // 5 + 3 + 0 = 8
        apply_and_check(4'b1111, 4'b0000, 1'b0); // 15 + 0 + 0 = 15
        apply_and_check(4'b1111, 4'b0000, 1'b1); // 15 + 0 + 1 = 16 (worst-case carry prop)
        apply_and_check(4'b1010, 4'b0111, 1'b1); // 10 + 7 + 1 = 18
        apply_and_check(4'b1111, 4'b1111, 1'b1); // 15 + 15 + 1 = 31

        // Exhaustive verification of all 512 combinations (a[3:0] x b[3:0] x cin)
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin
                    apply_and_check(i[3:0], j[3:0], k[0]);
                end
            end
        end

        // Flush pipeline
        apply_and_check(4'b0000, 4'b0000, 1'b0);
        apply_and_check(4'b0000, 4'b0000, 1'b0);

        if (errors == 0)
            $display("PART-III CLA4: ALL 518 TESTS PASSED (0 errors)");
        else
            $display("PART-III CLA4: FAILED with %0d errors", errors);
        $finish;
    end
endmodule
