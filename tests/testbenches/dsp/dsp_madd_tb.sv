/**
 * @file dsp_madd_tb.sv
 * @author Geeoon Chung
 * @brief testbench for the dsp_madd module
 */
module dsp_madd_tb #(
    parameter int CLOCK_PERIOD=100,
    parameter bit IREG=0,
    parameter bit MREG=0,
    parameter bit PREG=0,
    parameter int A_BITS=25,
    parameter int B_BITS=18,
    parameter int C_BITS=48,
    parameter int RES_BITS=C_BITS
) ();
    // inputs
    logic clk;
    logic rst;
    logic signed [A_BITS-1:0] A;
    logic signed [B_BITS-1:0] B;
    logic signed [C_BITS-1:0] C;
    logic en;

    // outputs
    logic signed [RES_BITS-1:0] res;
    logic valid;

    dsp_madd #(
        .IREG(IREG),
        .MREG(MREG),
        .PREG(PREG),
        .A_BITS(A_BITS),
        .B_BITS(B_BITS),
        .C_BITS(C_BITS),
        .RES_BITS(RES_BITS)
    ) dut (
        .clk, .rst, .A, .B, .C, .en,  // inputs
        .res, .valid  // outputs
    );

    initial begin
        clk = 0;
        forever begin
            #(CLOCK_PERIOD/2) clk = ~clk;
        end  // forever
    end  // initial

    initial begin
        // dump waveforms
        $dumpfile("waveforms/dsp_madd_tb.vcd");
        $dumpvars;

        $display(" -- Starting dsp_madd test -- ");
        // reset
        rst = 1;
        #5;
        @(posedge clk); #5;
        rst = 0;
        
        $display(" -- FINISHED TESTS -- ");
        $finish;
    end
endmodule  // dsp_madd_tb