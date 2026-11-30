`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:09:10
// Design Name: 
// Module Name: wb_stage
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

// Writeback stage (combinational): extracts and extends load data, then
// selects the value written to rd. Memory is little-endian.
module wb_stage (
    input  logic [`RV32_DATA_W-1:0] ex_result_w,   // ALU result, PC+4 or address
    input  logic [`RV32_DATA_W-1:0] dmem_rdata_w,  // from BRAM port A
    input  logic [2:0]              funct3_w,
    input  logic                    mem_to_reg_w,

    output logic [`RV32_DATA_W-1:0] rd_data_w
);

    // funct3 encodings of the loads
    localparam logic [2:0] LB  = 3'b000;
    localparam logic [2:0] LH  = 3'b001;
    localparam logic [2:0] LW  = 3'b010;
    localparam logic [2:0] LBU = 3'b100;
    localparam logic [2:0] LHU = 3'b101;

    logic [7:0]              byte_w;
    logic [15:0]             half_w;
    logic [`RV32_DATA_W-1:0] load_data_w;

    // Lane selection from the low address bits
    always_comb begin
        case (ex_result_w[1:0])
            2'd0:    byte_w = dmem_rdata_w[7:0];
            2'd1:    byte_w = dmem_rdata_w[15:8];
            2'd2:    byte_w = dmem_rdata_w[23:16];
            default: byte_w = dmem_rdata_w[31:24];
        endcase
    end

    // Misaligned LH/LW ignore the low address bits (no trap yet)
    assign half_w = ex_result_w[1] ? dmem_rdata_w[31:16] : dmem_rdata_w[15:0];

    // Sign or zero extension
    always_comb begin
        case (funct3_w)
            LB:      load_data_w = {{24{byte_w[7]}}, byte_w};
            LH:      load_data_w = {{16{half_w[15]}}, half_w};
            LW:      load_data_w = dmem_rdata_w;
            LBU:     load_data_w = {24'b0, byte_w};
            LHU:     load_data_w = {16'b0, half_w};
            default: load_data_w = dmem_rdata_w;
        endcase
    end

    assign rd_data_w = mem_to_reg_w ? load_data_w : ex_result_w;

endmodule
