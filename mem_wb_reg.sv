`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:09:10
// Design Name: 
// Module Name: mem_wb_reg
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

// MEM/WB pipeline register.
// Load data is not registered here: the data BRAM output already is, and
// goes straight to wb_stage as dmem_rdata_w. No stall or flush.
module mem_wb_reg (
    input  logic                        clk,
    input  logic                        rst,           // synchronous, active-high

    // from memory
    input  logic [`RV32_DATA_W-1:0]     ex_result_m,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_m,
    input  logic [2:0]                  funct3_m,      // load size and sign
    input  logic                        reg_write_m,
    input  logic                        mem_to_reg_m,

    // to writeback
    output logic [`RV32_DATA_W-1:0]     ex_result_w,
    output logic [`RV32_REG_ADDR_W-1:0] rd_addr_w,
    output logic [2:0]                  funct3_w,
    output logic                        reg_write_w,
    output logic                        mem_to_reg_w
);

    always_ff @(posedge clk) begin
        if (rst) begin
            ex_result_w  <= '0;
            rd_addr_w    <= '0;
            funct3_w     <= '0;
            reg_write_w  <= 1'b0;
            mem_to_reg_w <= 1'b0;
        end else begin
            ex_result_w  <= ex_result_m;
            rd_addr_w    <= rd_addr_m;
            funct3_w     <= funct3_m;
            reg_write_w  <= reg_write_m;
            mem_to_reg_w <= mem_to_reg_m;
        end
    end

endmodule
