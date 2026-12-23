/**
 * @file dtypes.sv
 * @author Geeoon Chung
 * @brief data types used for FFT
 */
package dtypes;
    localparam real pi = 3.141592653589793;

    virtual class ComplexTypes #(parameter int DEPTH);
        typedef struct packed {
            logic signed [DEPTH-1:0] re;
            logic signed [DEPTH-1:0] im;
        } complex_t;

        static function automatic bit unsigned [DEPTH-1:0] e_exp_re(
            int k,
            int N
        );
            // compute real{e^(-2*pi*j*k/N)}
            // return unsigned bits, should mul by this, then ASR the result
            // so it's (signed * unsigned (return value)) >> DEPTH
            int out = int'($cos(2.0*pi*k/N) * (2**(DEPTH-1)));
            return (DEPTH)'(out);
        endfunction  // e_exp_re

        static function automatic bit unsigned [DEPTH-1:0] e_exp_im(
            int k,
            int N
        );
            // compute imag{e^(-2*pi*j*k/N)}
            // return unsigned bits, should mul by this, then ASR the result
            // so it's (signed * unsigned (return value)) >> DEPTH
            int out = int'($sin(2.0*pi*k/N) * (2**(DEPTH-1)) * -1);
            return (DEPTH)'(out);
        endfunction  // e_exp_im
    endclass  // ComplexTypes
endpackage  // dtypes
