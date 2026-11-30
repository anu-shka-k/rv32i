`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Anushka Kulkarni
// 
// Create Date: 23.11.2026 14:26:19
// Design Name: 
// Module Name: rv32im_soc_top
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

// RV32I SoC: 5-stage core with separate instruction and data BRAMs.
// BRAM port A belongs to the core; port B is brought out of the SoC.
// Load memories through port B with rst held high, then release rst.
module rv32i_soc_top #(
    parameter int IMEM_AW = 12,   // word address bits: 4K words = 16 KiB
    parameter int DMEM_AW = 12
) (
    input  logic                       clk,
    input  logic                       rst,   // synchronous, active-high

    // external access to instruction memory
    input  logic                       ext_imem_en,
    input  logic [`RV32_BYTE_EN_W-1:0] ext_imem_wstrb,
    input  logic [`RV32_ADDR_W-1:0]    ext_imem_addr,    // byte address
    input  logic [`RV32_DATA_W-1:0]    ext_imem_wdata,
    output logic [`RV32_DATA_W-1:0]    ext_imem_rdata,

    // external access to data memory
    input  logic                       ext_dmem_en,
    input  logic [`RV32_BYTE_EN_W-1:0] ext_dmem_wstrb,
    input  logic [`RV32_ADDR_W-1:0]    ext_dmem_addr,    // byte address
    input  logic [`RV32_DATA_W-1:0]    ext_dmem_wdata,
    output logic [`RV32_DATA_W-1:0]    ext_dmem_rdata
);

    logic                       imem_en_f;
    logic [`RV32_ADDR_W-1:0]    imem_addr_f;
    logic [`RV32_DATA_W-1:0]    imem_rdata_d;
    logic [`RV32_ADDR_W-1:0]    dmem_addr_m;
    logic [`RV32_DATA_W-1:0]    dmem_wdata_m;
    logic [`RV32_BYTE_EN_W-1:0] dmem_wstrb_m;
    logic [`RV32_DATA_W-1:0]    dmem_rdata_w;

    rv32i_core u_core (
        .clk,
        .rst,
        .imem_en_f,
        .imem_addr_f,
        .imem_rdata_d,
        .dmem_addr_m,
        .dmem_wdata_m,
        .dmem_wstrb_m,
        .dmem_rdata_w
    );

    tdp_bram #(.AW(IMEM_AW)) u_imem_bram (
        .clk,
        // port A: instruction fetch (read only)
        .en_a    (imem_en_f),
        .wstrb_a ('0),
        .addr_a  (imem_addr_f[IMEM_AW+1:2]),
        .wdata_a ('0),
        .rdata_a (imem_rdata_d),
        // port B: external
        .en_b    (ext_imem_en),
        .wstrb_b (ext_imem_wstrb),
        .addr_b  (ext_imem_addr[IMEM_AW+1:2]),
        .wdata_b (ext_imem_wdata),
        .rdata_b (ext_imem_rdata)
    );

    tdp_bram #(.AW(DMEM_AW)) u_dmem_bram (
        .clk,
        // port A: load/store
        .en_a    (1'b1),
        .wstrb_a (dmem_wstrb_m),
        .addr_a  (dmem_addr_m[DMEM_AW+1:2]),
        .wdata_a (dmem_wdata_m),
        .rdata_a (dmem_rdata_w),
        // port B: external
        .en_b    (ext_dmem_en),
        .wstrb_b (ext_dmem_wstrb),
        .addr_b  (ext_dmem_addr[DMEM_AW+1:2]),
        .wdata_b (ext_dmem_wdata),
        .rdata_b (ext_dmem_rdata)
    );

endmodule
