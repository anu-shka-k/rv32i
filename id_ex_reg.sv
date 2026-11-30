`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:04:23
// Design Name: 
// Module Name: id_ex_reg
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

// ID/EX pipeline register.
// flush_e inserts a bubble (load-use hazard or redirect) by clearing the
// control bits. No stall input: a load-use stall holds F and D only.
module id_ex_reg (
    // global and hazard control
    input  logic                          clk,
    input  logic                          rst,
    input  logic                          flush_e,

    // from decode
    input  logic [`RV32_ADDR_W-1:0]       pc_d,
    input  logic [`RV32_DATA_W-1:0]       rs1_data_d,
    input  logic [`RV32_DATA_W-1:0]       rs2_data_d,
    input  logic [`RV32_DATA_W-1:0]       imm_d,
    input  logic [`RV32_REG_ADDR_W-1:0]   rs1_addr_d,
    input  logic [`RV32_REG_ADDR_W-1:0]   rs2_addr_d,
    input  logic [`RV32_REG_ADDR_W-1:0]   rd_addr_d,
    input  logic [2:0]                    funct3_d,
    input  logic [`RV32_ALU_OP_W-1:0]     alu_op_d,
    input  logic [1:0]                    alu_a_sel_d,
    input  logic                          alu_b_sel_d,
    input  logic                          is_branch_d,
    input  logic                          is_jal_d,
    input  logic                          is_jalr_d,
    input  logic                          mem_read_d,
    input  logic                          mem_write_d,
    input  logic                          reg_write_d,
    input  logic                          mem_to_reg_d,

    // to execute
    output logic [`RV32_ADDR_W-1:0]       pc_e,
    output logic [`RV32_DATA_W-1:0]       rs1_data_e,
    output logic [`RV32_DATA_W-1:0]       rs2_data_e,
    output logic [`RV32_DATA_W-1:0]       imm_e,
    output logic [`RV32_REG_ADDR_W-1:0]   rs1_addr_e,
    output logic [`RV32_REG_ADDR_W-1:0]   rs2_addr_e,
    output logic [`RV32_REG_ADDR_W-1:0]   rd_addr_e,
    output logic [2:0]                    funct3_e,
    output logic [`RV32_ALU_OP_W-1:0]     alu_op_e,
    output logic [1:0]                    alu_a_sel_e,
    output logic                          alu_b_sel_e,
    output logic                          is_branch_e,
    output logic                          is_jal_e,
    output logic                          is_jalr_e,
    output logic                          mem_read_e,
    output logic                          mem_write_e,
    output logic                          reg_write_e,
    output logic                          mem_to_reg_e
);

    // Data and select fields: a bubble ignores them, so no flush needed
    always_ff @(posedge clk) begin
        if (rst) begin
            pc_e         <= '0;
            rs1_data_e   <= '0;
            rs2_data_e   <= '0;
            imm_e        <= '0;
            rs1_addr_e   <= '0;
            rs2_addr_e   <= '0;
            rd_addr_e    <= '0;
            funct3_e     <= '0;
            alu_op_e     <= `RV32_ALU_ADD;
            alu_a_sel_e  <= '0;
            alu_b_sel_e  <= '0;
        end else begin
            pc_e         <= pc_d;
            rs1_data_e   <= rs1_data_d;
            rs2_data_e   <= rs2_data_d;
            imm_e        <= imm_d;
            rs1_addr_e   <= rs1_addr_d;
            rs2_addr_e   <= rs2_addr_d;
            rd_addr_e    <= rd_addr_d;
            funct3_e     <= funct3_d;
            alu_op_e     <= alu_op_d;
            alu_a_sel_e  <= alu_a_sel_d;
            alu_b_sel_e  <= alu_b_sel_d;
        end
    end

    // Control bits: anything that changes state or redirects the PC
    always_ff @(posedge clk) begin
        if (rst || flush_e) begin
            is_branch_e  <= 1'b0;
            is_jal_e     <= 1'b0;
            is_jalr_e    <= 1'b0;
            mem_read_e   <= 1'b0;
            mem_write_e  <= 1'b0;
            reg_write_e  <= 1'b0;
            mem_to_reg_e <= 1'b0;
        end else begin
            is_branch_e  <= is_branch_d;
            is_jal_e     <= is_jal_d;
            is_jalr_e    <= is_jalr_d;
            mem_read_e   <= mem_read_d;
            mem_write_e  <= mem_write_d;
            reg_write_e  <= reg_write_d;
            mem_to_reg_e <= mem_to_reg_d;
        end
    end

endmodule