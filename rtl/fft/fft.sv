/**
 * @file fft.sv
 * @author Geeoon Chung
 * @brief pipelined Cooley-Tukey FFT
 * @param CLOG2N        number of input samples as an exponential; 2^CLOG2N
 * @param DEPTH         the bit depth of each input sample
 * @param[in] clk       the clock driving the sequential logic
 * @param[in] rst       the active high reset signal
 * @param[in] en        the active high enable signal
 * @param[in] waveform  the waveform to perform the FFT on
 * @param[out] res      the result of the FFT
 * @param[out] valid    whether the \p res is valid
 */
import dtypes::*;

module fft #(
    parameter int CLOG2N,
    parameter int DEPTH
)(
    input logic clk,
    input logic rst,
    input logic en,
    input ComplexTypes#(.DEPTH(DEPTH))::complex_t waveform [0:2**CLOG2N-1],

    output ComplexTypes#(.DEPTH(DEPTH+CLOG2N+1))::complex_t res [0:2**CLOG2N-1],
    output logic valid
);
    if (CLOG2N < 0) $error("CLOG2N must be greater than or equal to 0");
    if (DEPTH < 1) $error("DEPTH must be greater than 0");

    logic next_valid;
    ComplexTypes#(.DEPTH(DEPTH+CLOG2N+1))::complex_t next_res [0:2**CLOG2N-1];
    
    generate;
        if (CLOG2N > 0) begin
            // recursive case
            // split in half
            ComplexTypes#(.DEPTH(DEPTH))::complex_t evens [0:2**(CLOG2N-1)-1];
            ComplexTypes#(.DEPTH(DEPTH))::complex_t odds [0:2**(CLOG2N-1)-1];
            for (genvar i = 0; i < 2**(CLOG2N-1); i++) begin
                assign evens[i] = waveform[2*i];
                assign odds[i] = waveform[2*i+1];
            end  // for i

            // calculate result of halves
            ComplexTypes#(.DEPTH(DEPTH+CLOG2N))::complex_t even_fft_res [0:2**(CLOG2N-1)-1];
            ComplexTypes#(.DEPTH(DEPTH+CLOG2N))::complex_t odd_fft_res [0:2**(CLOG2N-1)-1];
            logic odd_valid;
            fft #(
                .CLOG2N(CLOG2N-1),
                .DEPTH(DEPTH)
            ) even_fft (
                .clk,
                .rst,
                .en,
                .waveform(evens),

                .res(even_fft_res),
                .valid()  // not needed since it is the same depth as odd
            );
            fft #(
                .CLOG2N(CLOG2N-1),
                .DEPTH(DEPTH)
            ) odd_fft (
                .clk,
                .rst,
                .en,
                .waveform(odds),

                .res(odd_fft_res),
                .valid(odd_valid)
            );

            // compute sum of both halves of the FFT
            for (genvar i = 0; i < 2**(CLOG2N-1); i++) begin
                assign next_res[i].re = '0;
                assign next_res[i].im = '0;
                assign next_res[i+2**(CLOG2N-1)].re = '0;
                assign next_res[i+2**(CLOG2N-1)].im = '0;
                // assign next_res[i].re = even_fft_res[i] + ;
                // assign next_res[i].im = even_fft_res[i] + ;
                // assign next_res[i+2**(CLOG2N-1)].re = even_fft_res[i] - ;
                // assign next_res[i+2**(CLOG2N-1)].im = even_fft_res[i] - ;
            end  // for i
            assign next_valid = odd_valid;
        end else begin
            // base case
            // return our input with sign extend
            for (genvar i = 0; i < 2**CLOG2N; i++) begin
                assign next_res[i].re = { waveform[i].re[DEPTH-1], waveform[i].re };
                assign next_res[i].im = { waveform[i].im[DEPTH-1], waveform[i].im };
            end  // for i
            assign next_valid = en;
        end
    endgenerate


    // sequential/pipeline stage logic
    always_ff @(posedge clk) begin
        res <= next_res;
        valid <= next_valid;
    end  // always_ff
endmodule  // fft
