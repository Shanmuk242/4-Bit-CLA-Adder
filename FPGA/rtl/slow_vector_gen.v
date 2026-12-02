// ---------------------------------------------------------------------------
// slow_vector_gen.v
// Part-III hardware-validation stimulus generator.
//
// Produces a slow auto-incrementing test vector so the adder under test can
// be exercised and probed with an oscilloscope even on boards that have no
// switches or buttons.
//
//   vec  : changes once every 2^TICK_DIV clock cycles (~763 Hz @ 100 MHz)
//   trig : square wave with period 2^TICK_DIV cycles — use as scope trigger
//
// Both registers are initialised with INIT values (no reset port), so the
// design needs only a clock on any board.
// ---------------------------------------------------------------------------
`timescale 1ns/1ps

module slow_vector_gen #(
    parameter integer VEC_W    = 16,  // width of the test vector
    parameter integer TICK_DIV = 17   // 2^17 cycles @ 100 MHz = 1.31 ms
)(
    input  wire             clk,
    output reg  [VEC_W-1:0] vec,
    output wire             trig
);
    reg [TICK_DIV-1:0] div_cnt = {TICK_DIV{1'b0}};
    initial vec = {VEC_W{1'b0}};

    wire vec_tick = &div_cnt;             // one cycle when the counter wraps

    always @(posedge clk) begin
        if (vec_tick) begin
            vec     <= vec + 1'b1;
            div_cnt <= {TICK_DIV{1'b0}};
        end else begin
            div_cnt <= div_cnt + 1'b1;
        end
    end

    assign trig = div_cnt[TICK_DIV-1];    // ~763 Hz square wave (scope trigger)
endmodule
