`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:15:14
// Design Name: 
// Module Name: hazard_unit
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

// Hazard unit (combinational).
// Load-use: hold F and D for one cycle and put a bubble in EX.
// Redirect: squash the two younger instructions (in F and D).
module hazard_unit (
    // decode stage
    input  logic [`RV32_REG_ADDR_W-1:0] rs1_addr_d,
    input  logic [`RV32_REG_ADDR_W-1:0] rs2_addr_d,
    input  logic                        uses_rs1_d,
    input  logic                        uses_rs2_d,

    // execute stage
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_e,
    input  logic                        mem_read_e,
    input  logic                        redirect_e,

    output logic                        stall_f,
    output logic                        stall_d,
    output logic                        flush_d,
    output logic                        flush_e
);

    logic load_use;

    assign load_use = mem_read_e && (rd_addr_e != '0) && ((uses_rs1_d && (rs1_addr_d == rd_addr_e)) || (uses_rs2_d && (rs2_addr_d == rd_addr_e)));

    assign stall_f = load_use;
    assign stall_d = load_use;
    assign flush_d = redirect_e;
    assign flush_e = load_use || redirect_e;

endmodule