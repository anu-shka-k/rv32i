`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 17:31:18
// Design Name: 
// Module Name: tdp_bram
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

// True dual-port block RAM, byte write enables, synchronous read-first.
// Do not rely on results if both ports hit one word and either writes.
module tdp_bram #(
    parameter int AW = 12
) (
    input  logic                       clk,

    input  logic                       en_a,
    input  logic [`RV32_BYTE_EN_W-1:0] wstrb_a,
    input  logic [AW-1:0]              addr_a,
    input  logic [`RV32_DATA_W-1:0]    wdata_a,
    output logic [`RV32_DATA_W-1:0]    rdata_a,

    input  logic                       en_b,
    input  logic [`RV32_BYTE_EN_W-1:0] wstrb_b,
    input  logic [AW-1:0]              addr_b,
    input  logic [`RV32_DATA_W-1:0]    wdata_b,
    output logic [`RV32_DATA_W-1:0]    rdata_b
);

    (* ram_style = "block" *)
    logic [`RV32_DATA_W-1:0] mem [0:(1<<AW)-1];

    // Plain 'always': two processes write mem, which always_ff forbids
    always @(posedge clk) begin
        if (en_a) begin
            for (int i = 0; i < `RV32_BYTE_EN_W; i++)
                if (wstrb_a[i]) mem[addr_a][8*i +: 8] <= wdata_a[8*i +: 8];
            rdata_a <= mem[addr_a];
        end
    end

    always @(posedge clk) begin
        if (en_b) begin
            for (int i = 0; i < `RV32_BYTE_EN_W; i++)
                if (wstrb_b[i]) mem[addr_b][8*i +: 8] <= wdata_b[8*i +: 8];
            rdata_b <= mem[addr_b];
        end
    end

endmodule
