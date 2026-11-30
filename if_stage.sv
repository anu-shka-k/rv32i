`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 15:28:48
// Design Name: 
// Module Name: if_stage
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

// Instruction fetch stage (combinational).
// Instruction memory has synchronous reads: the address is issued in F
// and the instruction appears in D after the next clock edge.
module if_stage (
    input  logic [`RV32_ADDR_W-1:0] pc_f,           // from pc_reg
    input  logic                    stall_d,        // from hazard_unit
    input  logic                    redirect_e,     // taken branch or jump
    input  logic [`RV32_ADDR_W-1:0] redirect_pc_e,  // target from ex_stage

    output logic [`RV32_ADDR_W-1:0] pc_next_f,      // to pc_reg
    output logic [`RV32_ADDR_W-1:0] imem_addr_f,    // byte address
    output logic                    imem_en_f       // BRAM port A enable
);

    // Predict not-taken: fetch sequentially unless EX redirects
    assign pc_next_f = redirect_e ? redirect_pc_e
                                  : pc_f + `RV32_ADDR_W'd4;

    assign imem_addr_f = pc_f;

    // Hold the BRAM output while decode is stalled
    assign imem_en_f = !stall_d;

endmodule
