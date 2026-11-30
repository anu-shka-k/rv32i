`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 17:59:30
// Design Name: 
// Module Name: imm_gen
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

// Immediate generator (decode stage, combinational).
// Layouts follow "Types of immediate" (Figure 1) in the RV32I spec.
// The sign bit is always instr_d[31].
module imm_gen (
    input  logic [`RV32_DATA_W-1:0]     instr_d,
    input  logic [`RV32_IMM_TYPE_W-1:0] imm_type_d,  // from decoder
    output logic [`RV32_DATA_W-1:0]     imm_d
);

    always_comb begin
        case (imm_type_d)
            // loads, ALU-immediate, JALR
            `RV32_IMM_I: imm_d = {{21{instr_d[31]}}, instr_d[30:20]};
            // stores
            `RV32_IMM_S: imm_d = {{21{instr_d[31]}}, instr_d[30:25], instr_d[11:7]};
            // conditional branches
            `RV32_IMM_B: imm_d = {{20{instr_d[31]}}, instr_d[7], instr_d[30:25], instr_d[11:8], 1'b0};
            // LUI, AUIPC
            `RV32_IMM_U: imm_d = {instr_d[31:12], 12'b0};
            // JAL
            `RV32_IMM_J: imm_d = {{12{instr_d[31]}}, instr_d[19:12], instr_d[20], instr_d[30:21], 1'b0};
            default:     imm_d = '0;
        endcase
    end

endmodule