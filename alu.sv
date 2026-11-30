`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:04:23
// Design Name: 
// Module Name: alu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`include "rv32i_macros.svh"

// Arithmetic logic unit (execute stage, combinational).
// Overflow is ignored; results are the low 32 bits.
module alu (
    input  logic [`RV32_DATA_W-1:0]   operand_a_e,
    input  logic [`RV32_DATA_W-1:0]   operand_b_e,
    input  logic [`RV32_ALU_OP_W-1:0] alu_op_e,

    output logic [`RV32_DATA_W-1:0]   alu_result_e
);

    // Shifts use only the low 5 bits of operand B
    logic [4:0] shamt;
    assign shamt = operand_b_e[4:0];

    always_comb begin
        case (alu_op_e)
            `RV32_ALU_ADD:  alu_result_e = operand_a_e + operand_b_e;
            `RV32_ALU_SUB:  alu_result_e = operand_a_e - operand_b_e;
            `RV32_ALU_SLL:  alu_result_e = operand_a_e << shamt;
            `RV32_ALU_SLT:  alu_result_e = {31'b0, $signed(operand_a_e) < $signed(operand_b_e)};
            `RV32_ALU_SLTU: alu_result_e = {31'b0, operand_a_e < operand_b_e};
            `RV32_ALU_XOR:  alu_result_e = operand_a_e ^ operand_b_e;
            `RV32_ALU_SRL:  alu_result_e = operand_a_e >> shamt;
            `RV32_ALU_SRA:  alu_result_e = $signed(operand_a_e) >>> shamt;
            `RV32_ALU_OR:   alu_result_e = operand_a_e | operand_b_e;
            `RV32_ALU_AND:  alu_result_e = operand_a_e & operand_b_e;
            default:        alu_result_e = '0;
        endcase
    end

endmodule