`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:09:10
// Design Name: 
// Module Name: ex_mem_reg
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

// EX/MEM pipeline register.
// No stall or flush: whatever is in EX is older than anything being
// squashed or held, so it always advances to MEM.
module ex_mem_reg (
    input  logic                        clk,
    input  logic                        rst,           // synchronous, active-high

    // from execute
    input  logic [`RV32_DATA_W-1:0]     ex_result_e,
    input  logic [`RV32_DATA_W-1:0]     store_data_e,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_e,
    input  logic [2:0]                  funct3_e,
    input  logic                        mem_write_e,
    input  logic                        reg_write_e,
    input  logic                        mem_to_reg_e,

    // to memory
    output logic [`RV32_DATA_W-1:0]     ex_result_m,
    output logic [`RV32_DATA_W-1:0]     store_data_m,
    output logic [`RV32_REG_ADDR_W-1:0] rd_addr_m,
    output logic [2:0]                  funct3_m,
    output logic                        mem_write_m,
    output logic                        reg_write_m,
    output logic                        mem_to_reg_m
);

    always_ff @(posedge clk) begin
        if (rst) begin
            ex_result_m  <= '0;
            store_data_m <= '0;
            rd_addr_m    <= '0;
            funct3_m     <= '0;
            mem_write_m  <= 1'b0;
            reg_write_m  <= 1'b0;
            mem_to_reg_m <= 1'b0;
        end else begin
            ex_result_m  <= ex_result_e;
            store_data_m <= store_data_e;
            rd_addr_m    <= rd_addr_e;
            funct3_m     <= funct3_e;
            mem_write_m  <= mem_write_e;
            reg_write_m  <= reg_write_e;
            mem_to_reg_m <= mem_to_reg_e;
        end
    end

endmodule