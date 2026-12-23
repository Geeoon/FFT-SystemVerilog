/**
 * @file madd.sv
 * @author Geeoon Chung
 * @brief multiply then add
 * @note you may want to register your outputs in addition to setting \p IREG to 1
 *      to break up routing
 * @note \p en is only for keeping track of "valid"
 * @param IREG          1 to register the inputs
 * @param MREG          1 to pipeline the intermediate multiply result
 * @param PREG          1 to pipeline the entire output
 * @param A_BITS        bit width of first operand \p A
 * @param B_BITS        bit width of second operand \p B
 * @param C_BITS        bit widht of third operand \p C 
 * @param RES_BITS      bit width of the result \p res
 * @param[in] clk       the clock driving the pipeline flip flops
 * @param[in] A         the first operand of the MUL
 * @param[in] B         the second operand of the MUL
 * @param[in] C         the post-add operand
 * @param[in] en        the enable signal
 * @param[out] res      the result of the multiply-add
 * @param[out] valid    1 if the output is valid
 */
module dsp_madd #(
    parameter bit IREG=0,
    parameter bit MREG=0,
    parameter bit PREG=0,
    parameter int A_BITS=25,
    parameter int B_BITS=18,
    parameter int C_BITS=48,
    parameter int RES_BITS=C_BITS
) (
    input logic clk,
    input logic signed [A_BITS-1:0] A,
    input logic signed [B_BITS-1:0] B,
    input logic signed [C_BITS-1:0] C,
    input logic en,

    output logic signed [RES_BITS-1:0] res
);
    if (A_BITS < 0) $error("A_BITS must be greater than 0");
    if (B_BITS < 0) $error("B_BITS must be greater than 0");
    if (C_BITS < 0) $error("C_BITS must be greater than 0");
    if ((RES_BITS < (A_BITS + C_BITS)) | (RES_BITS < C_BITS)) $error("RES_BITS must be greater than or equal to A_BITS + B_BITS and C_BITS");

    if (IREG) begin
        logic signed [A_BITS-1:0] mul_a_in_ireg;
        logic signed [B_BITS-1:0] mul_b_in_ireg;
        logic signed [C_BITS-1:0] add_c_in_ireg;
        logic valid_ireg;
    end  // input logic
    if (MREG) begin
        logic signed [RES_BITS-1:0] mul_res_mreg;
        logic signed [C_BITS-1:0] add_c_in_mreg;
        logic valid_mreg;
    end  // intermediate multiply logic
    if (PREG) begin
        logic signed [RES_BITS-1:0] add_res_preg;
        logic valid_preg;
    end  // output logic

    // inputs and outputs for math modules
    logic signed [A_BITS-1:0] mul_a_in;
    logic signed [B_BITS-1:0] mul_b_in;
    logic signed [RES_BITS-1:0] mul_res;
    logic signed [RES_BITS-1:0] add_mul_in;
    logic signed [C_BITS-1:0] add_c_in;
    logic signed [RES_BITS-1:0] add_res;

    always_comb begin
        if (~IREG) begin
            mul_a_in_ireg = A;
            mul_b_in_ireg = B;
            add_c_in_ireg = C;
            valid_ireg = en;
        end  // input wires
        if (~MREG) begin
            mul_res_mreg = mul_res;
            add_c_in_mreg = add_c_in_ireg;
            valid_mreg = valid_ireg;
        end  // intermediate multiply wires
        if (~PREG) begin
            res = add_res;
            valid_preg = valid_mreg;
        end  // output wires
        valid = valid_preg;

        // MULTIPLY
        mul_a_in = mul_a_in_ireg;
        mul_b_in = mul_b_in_ireg;
        mul_res = mul_a_in * mul_b_in;
        // ADD
        add_mul_in = mul_res_mreg;
        add_c_in = add_c_in_mreg;
        add_res = add_mul_in + add_c_in;

    end  // always_comb

    always_ff @(posedge clk) begin
        if (IREG) begin
            mul_a_in_ireg <= A;
            mul_b_in_ireg <= B;
            add_c_in_ireg <= C;
        end  // input registers
        if (MREG) begin
            mul_res_mreg <= mul_res;
            add_c_in_mreg <= add_c_in_ireg;
        end  // intermediate multiply registers
        if (PREG) begin
            res <= add_res;
        end  // output register
    end  // always_ff
endmodule  // dsp_madd
