`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 17:59:30
// Design Name: 
// Module Name: id_stage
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

// Instruction decode stage: decoder, immediate generator, register file.
// The only state is the register file; pc_d bypasses this stage.
module id_stage (
    input  logic                        clk,
    input  logic                        rst,          // synchronous, active-high
    input  logic [`RV32_DATA_W-1:0]     instr_d,      // from if_id_reg

    // writeback port
    input  logic                        reg_write_w,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_w,
    input  logic [`RV32_DATA_W-1:0]     rd_data_w,

    // operands
    output logic [`RV32_DATA_W-1:0]     rs1_data_d,
    output logic [`RV32_DATA_W-1:0]     rs2_data_d,
    output logic [`RV32_DATA_W-1:0]     imm_d,

    // register and function fields
    output logic [`RV32_REG_ADDR_W-1:0] rs1_addr_d,
    output logic [`RV32_REG_ADDR_W-1:0] rs2_addr_d,
    output logic [`RV32_REG_ADDR_W-1:0] rd_addr_d,
    output logic [2:0]                  funct3_d,
    output logic                        uses_rs1_d,   // to hazard_unit
    output logic                        uses_rs2_d,   // to hazard_unit

    // control
    output logic [`RV32_ALU_OP_W-1:0]   alu_op_d,
    output logic [1:0]                  alu_a_sel_d,
    output logic                        alu_b_sel_d,
    output logic                        is_branch_d,
    output logic                        is_jal_d,
    output logic                        is_jalr_d,
    output logic                        mem_read_d,
    output logic                        mem_write_d,
    output logic                        reg_write_d,
    output logic                        mem_to_reg_d
);

    logic [`RV32_IMM_TYPE_W-1:0] imm_type_d;

    decoder u_decoder (
        .instr_d,
        .imm_type_d,
        .rs1_addr_d,
        .rs2_addr_d,
        .rd_addr_d,
        .funct3_d,
        .uses_rs1_d,
        .uses_rs2_d,
        .alu_op_d,
        .alu_a_sel_d,
        .alu_b_sel_d,
        .is_branch_d,
        .is_jal_d,
        .is_jalr_d,
        .mem_read_d,
        .mem_write_d,
        .reg_write_d,
        .mem_to_reg_d
    );

    imm_gen u_imm_gen (
        .instr_d,
        .imm_type_d,
        .imm_d
    );

    regfile u_regfile (
        .clk,
        .rst,
        .rs1_addr_d,
        .rs2_addr_d,
        .rs1_data_d,
        .rs2_data_d,
        .reg_write_w,
        .rd_addr_w,
        .rd_data_w
    );

endmodule
