`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 15:28:48
// Design Name: 
// Module Name: pc_reg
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

// Program counter register (fetch stage)
module pc_reg #(
    parameter logic [`RV32_ADDR_W-1:0] RESET_PC = `RV32_RESET_PC
) (
    input logic clk,
    input logic rst,        // synchronous, active-high
    input logic stall_f,    // hold the PC (load-use hazard)
    input logic [`RV32_ADDR_W-1:0] pc_next_f,  // from if_stage: PC+4 or redirect target
    output logic [`RV32_ADDR_W-1:0] pc_f
);

    always_ff @(posedge clk) begin
        if (rst)
            pc_f <= RESET_PC;
        else if (!stall_f)
            pc_f <= pc_next_f;
    end

endmodule
