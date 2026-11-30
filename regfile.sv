`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 17:59:30
// Design Name: 
// Module Name: regfile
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

// Integer register file: 32 x 32-bit, 2 read ports, 1 write port.
// Reads are combinational and write-first; x0 always reads as zero.
module regfile (
    input  logic                        clk,
    input  logic                        rst,          // synchronous, active-high

    // read ports (decode stage)
    input  logic [`RV32_REG_ADDR_W-1:0] rs1_addr_d,
    input  logic [`RV32_REG_ADDR_W-1:0] rs2_addr_d,
    output logic [`RV32_DATA_W-1:0]     rs1_data_d,
    output logic [`RV32_DATA_W-1:0]     rs2_data_d,

    // write port (writeback stage)
    input  logic                        reg_write_w,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_w,
    input  logic [`RV32_DATA_W-1:0]     rd_data_w
);

    localparam int NUM_REGS = 1 << `RV32_REG_ADDR_W;

    // x0 has no storage
    logic [`RV32_DATA_W-1:0] regs [1:NUM_REGS-1];

    logic write_en;
    assign write_en = reg_write_w && (rd_addr_w != '0);

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 1; i < NUM_REGS; i++)
                regs[i] <= '0;
        end else if (write_en) begin
            regs[rd_addr_w] <= rd_data_w;
        end
    end

    // Bypass covers the W-to-D hazard (same-cycle write and read)
    always_comb begin
        if (rs1_addr_d == '0)
            rs1_data_d = '0;
        else if (write_en && (rd_addr_w == rs1_addr_d))
            rs1_data_d = rd_data_w;
        else
            rs1_data_d = regs[rs1_addr_d];
    end

    always_comb begin
        if (rs2_addr_d == '0)
            rs2_data_d = '0;
        else if (write_en && (rd_addr_w == rs2_addr_d))
            rs2_data_d = rd_data_w;
        else
            rs2_data_d = regs[rs2_addr_d];
    end

endmodule
