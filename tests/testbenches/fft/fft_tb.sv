/**
 * @file fft_tb.sv
 * @author Geeoon Chung
 * @brief testbench for the fft module
 */
import dtypes::*;

module fft_tb #(
    parameter int CLOCK_PERIOD=100,
    parameter int CLOG2N=$clog2(4),
    parameter int DEPTH=1
) ();
    // inputs
    logic clk, rst, en;
    ComplexTypes#(.DEPTH(DEPTH))::complex_t waveform [0:2**CLOG2N-1];

    // outputs
    ComplexTypes#(.DEPTH(DEPTH+CLOG2N+1))::complex_t res [0:2**CLOG2N-1];
    logic valid;

    // fft #(
    //     .CLOG2N(CLOG2N),
    //     .DEPTH(DEPTH)
    // ) dut (
    //     .clk, .rst, .en, .waveform,  // inputs
    //     .res, .valid  // outputs
    // );

    initial begin
        clk = 0;
        forever begin
            #(CLOCK_PERIOD/2) clk = ~clk;
        end  // forever
    end  // initial

    initial begin
        // dump waveforms
        $dumpfile("waveforms/fft_tb.vcd");
        $dumpvars;

        $display(" -- Starting input_shifter test -- ");
        // reset
        rst = 1;
        waveform = '{default: '0};
        #5;
        @(posedge clk); #5;
        rst = 0;
        
        $display(" -- FINISHED TESTS -- ");
        $finish;
    end
endmodule  // input_shifter_tb