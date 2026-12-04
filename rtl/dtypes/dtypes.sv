/**
 * @file dtypes.sv
 * @author Geeoon Chung
 * @brief data types used for FFT
 */
real pi = 3.141592653589793;
package dtypes;
    virtual class ComplexTypes #(parameter int DEPTH);
        typedef struct packed {
            logic signed [DEPTH-1:0] re;
            logic signed [DEPTH-1:0] im;
        } complex_t;
        static function complex_t e_exp(
            int k,
            int N,
            logic [DEPTH-1:0] scalar
        );
            // compute e^(-2*pi*j*k/N) * scalar
            // return complex_t
            ComplexTypes#(.DEPTH(DEPTH*2))::complex_t out;
            out.re = $cos(2.0*pi*k/N) * scalar;  // not synthesizable
            out.im = $sin(2.0*pi*k/N) * -1 * scalar;  // not synthesizable
            return out;
        endfunction  // e_exp
    endclass  // ComplexTypes
endpackage  // dtypes
