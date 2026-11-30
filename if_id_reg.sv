`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 15:28:48
// Design Name: 
// Module Name: if_id_reg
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

// IF/ID pipeline register.
// The instruction is already registered inside the instruction BRAM, so
// this module registers only the PC and a valid bit.
module if_id_reg (
    input  logic                    clk,
    input  logic                    rst,           // synchronous, active-high
    input  logic                    stall_d,       // hold decode stage
    input  logic                    flush_d,       // squash after redirect
    input  logic [`RV32_ADDR_W-1:0] pc_f,
    input  logic [`RV32_DATA_W-1:0] imem_rdata_d,  // from BRAM port A

    output logic [`RV32_ADDR_W-1:0] pc_d,
    output logic [`RV32_DATA_W-1:0] instr_d
);

    logic valid_d;

    // Priority: reset, then flush, then stall
    always_ff @(posedge clk) begin
        if (rst || flush_d)
            valid_d <= 1'b0;
        else if (!stall_d)
            valid_d <= 1'b1;
    end

    always_ff @(posedge clk) begin
        if (rst)
            pc_d <= `RV32_RESET_PC;
        else if (!stall_d)
            pc_d <= pc_f;
    end

    // Present a NOP whenever the slot is invalid
    assign instr_d = valid_d ? imem_rdata_d : `RV32_NOP;

endmodule