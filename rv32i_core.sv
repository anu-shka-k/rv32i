`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 17:30:20
// Design Name: 
// Module Name: rv32i_core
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

// 5-stage in-order RV32I core: predict not-taken, branches resolve in EX.
module rv32i_core (
    input  logic                       clk,
    input  logic                       rst,

    // instruction memory (synchronous read)
    output logic                       imem_en_f,
    output logic [`RV32_ADDR_W-1:0]    imem_addr_f,
    input  logic [`RV32_DATA_W-1:0]    imem_rdata_d,

    // data memory (synchronous read)
    output logic [`RV32_ADDR_W-1:0]    dmem_addr_m,
    output logic [`RV32_DATA_W-1:0]    dmem_wdata_m,
    output logic [`RV32_BYTE_EN_W-1:0] dmem_wstrb_m,
    input  logic [`RV32_DATA_W-1:0]    dmem_rdata_w
);

    // fetch
    logic [`RV32_ADDR_W-1:0]     pc_f, pc_next_f;

    // decode
    logic [`RV32_ADDR_W-1:0]     pc_d;
    logic [`RV32_DATA_W-1:0]     instr_d, rs1_data_d, rs2_data_d, imm_d;
    logic [`RV32_REG_ADDR_W-1:0] rs1_addr_d, rs2_addr_d, rd_addr_d;
    logic [2:0]                  funct3_d;
    logic                        uses_rs1_d, uses_rs2_d;
    logic [`RV32_ALU_OP_W-1:0]   alu_op_d;
    logic [1:0]                  alu_a_sel_d;
    logic                        alu_b_sel_d;
    logic                        is_branch_d, is_jal_d, is_jalr_d;
    logic                        mem_read_d, mem_write_d;
    logic                        reg_write_d, mem_to_reg_d;

    // execute
    logic [`RV32_ADDR_W-1:0]     pc_e, redirect_pc_e;
    logic [`RV32_DATA_W-1:0]     rs1_data_e, rs2_data_e, imm_e;
    logic [`RV32_DATA_W-1:0]     ex_result_e, store_data_e;
    logic [`RV32_REG_ADDR_W-1:0] rs1_addr_e, rs2_addr_e, rd_addr_e;
    logic [2:0]                  funct3_e;
    logic [`RV32_ALU_OP_W-1:0]   alu_op_e;
    logic [1:0]                  alu_a_sel_e;
    logic                        alu_b_sel_e;
    logic                        is_branch_e, is_jal_e, is_jalr_e;
    logic                        mem_read_e, mem_write_e;
    logic                        reg_write_e, mem_to_reg_e;
    logic                        redirect_e;

    // memory
    logic [`RV32_DATA_W-1:0]     ex_result_m, store_data_m;
    logic [`RV32_REG_ADDR_W-1:0] rd_addr_m;
    logic [2:0]                  funct3_m;
    logic                        mem_write_m, reg_write_m, mem_to_reg_m;

    // writeback
    logic [`RV32_DATA_W-1:0]     ex_result_w, rd_data_w;
    logic [`RV32_REG_ADDR_W-1:0] rd_addr_w;
    logic [2:0]                  funct3_w;
    logic                        reg_write_w, mem_to_reg_w;

    // hazard and forwarding
    logic                        stall_f, stall_d, flush_d, flush_e;
    logic [1:0]                  fw_a_sel, fw_b_sel;

    // ---- Fetch ----
    pc_reg u_pc_reg (
        .clk, .rst, .stall_f, .pc_next_f, .pc_f
    );

    if_stage u_if_stage (
        .pc_f, .stall_d, .redirect_e, .redirect_pc_e,
        .pc_next_f, .imem_addr_f, .imem_en_f
    );

    if_id_reg u_if_id_reg (
        .clk, .rst, .stall_d, .flush_d, .pc_f, .imem_rdata_d,
        .pc_d, .instr_d
    );

    // ---- Decode ----
    id_stage u_id_stage (
        .clk, .rst, .instr_d,
        .reg_write_w, .rd_addr_w, .rd_data_w,
        .rs1_data_d, .rs2_data_d, .imm_d,
        .rs1_addr_d, .rs2_addr_d, .rd_addr_d, .funct3_d,
        .uses_rs1_d, .uses_rs2_d,
        .alu_op_d, .alu_a_sel_d, .alu_b_sel_d,
        .is_branch_d, .is_jal_d, .is_jalr_d,
        .mem_read_d, .mem_write_d, .reg_write_d, .mem_to_reg_d
    );

    id_ex_reg u_id_ex_reg (
        .clk, .rst, .flush_e,
        .pc_d, .rs1_data_d, .rs2_data_d, .imm_d,
        .rs1_addr_d, .rs2_addr_d, .rd_addr_d, .funct3_d,
        .alu_op_d, .alu_a_sel_d, .alu_b_sel_d,
        .is_branch_d, .is_jal_d, .is_jalr_d,
        .mem_read_d, .mem_write_d, .reg_write_d, .mem_to_reg_d,
        .pc_e, .rs1_data_e, .rs2_data_e, .imm_e,
        .rs1_addr_e, .rs2_addr_e, .rd_addr_e, .funct3_e,
        .alu_op_e, .alu_a_sel_e, .alu_b_sel_e,
        .is_branch_e, .is_jal_e, .is_jalr_e,
        .mem_read_e, .mem_write_e, .reg_write_e, .mem_to_reg_e
    );

    // ---- Execute ----
    ex_stage u_ex_stage (
        .pc_e, .rs1_data_e, .rs2_data_e, .imm_e, .funct3_e,
        .alu_op_e, .alu_a_sel_e, .alu_b_sel_e,
        .is_branch_e, .is_jal_e, .is_jalr_e,
        .fw_a_sel, .fw_b_sel,
        .fw_data_m (ex_result_m),
        .fw_data_w (rd_data_w),
        .ex_result_e, .store_data_e, .redirect_e, .redirect_pc_e
    );

    ex_mem_reg u_ex_mem_reg (
        .clk, .rst,
        .ex_result_e, .store_data_e, .rd_addr_e, .funct3_e,
        .mem_write_e, .reg_write_e, .mem_to_reg_e,
        .ex_result_m, .store_data_m, .rd_addr_m, .funct3_m,
        .mem_write_m, .reg_write_m, .mem_to_reg_m
    );

    // ---- Memory ----
    mem_stage u_mem_stage (
        .ex_result_m, .store_data_m, .funct3_m, .mem_write_m,
        .dmem_addr_m, .dmem_wdata_m, .dmem_wstrb_m
    );

    mem_wb_reg u_mem_wb_reg (
        .clk, .rst,
        .ex_result_m, .rd_addr_m, .funct3_m, .reg_write_m, .mem_to_reg_m,
        .ex_result_w, .rd_addr_w, .funct3_w, .reg_write_w, .mem_to_reg_w
    );

    // ---- Writeback ----
    wb_stage u_wb_stage (
        .ex_result_w, .dmem_rdata_w, .funct3_w, .mem_to_reg_w,
        .rd_data_w
    );

    // ---- Control ----
    hazard_unit u_hazard_unit (
        .rs1_addr_d, .rs2_addr_d, .uses_rs1_d, .uses_rs2_d,
        .rd_addr_e, .mem_read_e, .redirect_e,
        .stall_f, .stall_d, .flush_d, .flush_e
    );

    forwarding_unit u_forwarding_unit (
        .rs1_addr_e, .rs2_addr_e,
        .rd_addr_m, .reg_write_m,
        .rd_addr_w, .reg_write_w,
        .fw_a_sel, .fw_b_sel
    );

endmodule

