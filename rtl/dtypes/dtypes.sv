/**
 * @file dtypes.sv
 * @author Geeoon Chung
 * @brief data types used for FFT
 */
package dtypes;
    virtual class ComplexTypes #(parameter int DEPTH);
        typedef struct packed {
            logic signed [DEPTH-1:0] re;
            logic signed [DEPTH-1:0] im;
        } complex_t;
    endclass  // ComplexTypes
endpackage  // dtypes
