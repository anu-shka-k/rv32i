`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:04:23
// Design Name: 
// Module Name: ex_stage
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

// Execute stage (combinational): forwarding muxes, operand selection, ALU,
// branch comparison and control-flow redirect.
module ex_stage (
    // from id_ex_reg
    input  logic [`RV32_ADDR_W-1:0]   pc_e,
    input  logic [`RV32_DATA_W-1:0]   rs1_data_e,
    input  logic [`RV32_DATA_W-1:0]   rs2_data_e,
    input  logic [`RV32_DATA_W-1:0]   imm_e,
    input  logic [2:0]                funct3_e,
    input  logic [`RV32_ALU_OP_W-1:0] alu_op_e,
    input  logic [1:0]                alu_a_sel_e,
    input  logic                      alu_b_sel_e,
    input  logic                      is_branch_e,
    input  logic                      is_jal_e,
    input  logic                      is_jalr_e,

    // forwarding
    input  logic [1:0]                fw_a_sel,       // from forwarding_unit
    input  logic [1:0]                fw_b_sel,
    input  logic [`RV32_DATA_W-1:0]   fw_data_m,      // ex_result_m
    input  logic [`RV32_DATA_W-1:0]   fw_data_w,      // rd_data_w

    output logic [`RV32_DATA_W-1:0]   ex_result_e,    // ALU result or PC+4
    output logic [`RV32_DATA_W-1:0]   store_data_e,
    output logic                      redirect_e,
    output logic [`RV32_ADDR_W-1:0]   redirect_pc_e
);

    logic [`RV32_DATA_W-1:0] fw_rs1_data_e;
    logic [`RV32_DATA_W-1:0] fw_rs2_data_e;
    logic [`RV32_DATA_W-1:0] operand_a_e;
    logic [`RV32_DATA_W-1:0] operand_b_e;
    logic [`RV32_DATA_W-1:0] alu_result_e;
    logic                    branch_taken_e;

    // Forwarding muxes
    always_comb begin
        case (fw_a_sel)
            `RV32_FW_MEM: fw_rs1_data_e = fw_data_m;
            `RV32_FW_WB:  fw_rs1_data_e = fw_data_w;
            default:      fw_rs1_data_e = rs1_data_e;
        endcase
    end

    always_comb begin
        case (fw_b_sel)
            `RV32_FW_MEM: fw_rs2_data_e = fw_data_m;
            `RV32_FW_WB:  fw_rs2_data_e = fw_data_w;
            default:      fw_rs2_data_e = rs2_data_e;
        endcase
    end

    // Operand selection
    always_comb begin
        case (alu_a_sel_e)
            `RV32_ALU_A_PC:   operand_a_e = pc_e;
            `RV32_ALU_A_ZERO: operand_a_e = '0;
            default:          operand_a_e = fw_rs1_data_e;
        endcase
    end

    assign operand_b_e = (alu_b_sel_e == `RV32_ALU_B_IMM) ? imm_e : fw_rs2_data_e;

    alu u_alu (
        .operand_a_e,
        .operand_b_e,
        .alu_op_e,
        .alu_result_e
    );

    branch_comp u_branch_comp (
        .fw_rs1_data_e,
        .fw_rs2_data_e,
        .funct3_e,
        .branch_taken_e
    );

    // JAL and JALR write the return address to rd
    assign ex_result_e = (is_jal_e || is_jalr_e) ? pc_e + `RV32_ADDR_W'd4 : alu_result_e;

    assign store_data_e = fw_rs2_data_e;

    assign redirect_e = is_jal_e || is_jalr_e || (is_branch_e && branch_taken_e);

    // JALR clears bit 0 of the computed target
    assign redirect_pc_e = is_jalr_e ? {alu_result_e[`RV32_ADDR_W-1:1], 1'b0} : alu_result_e;

endmodule
