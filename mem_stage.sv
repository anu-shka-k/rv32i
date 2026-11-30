`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:09:10
// Design Name: 
// Module Name: mem_stage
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

// Memory stage (combinational): formats stores for the little-endian,
// byte-writable data BRAM. Load data arrives in W (synchronous read).
module mem_stage (
    input  logic [`RV32_DATA_W-1:0]    ex_result_m,   // effective address
    input  logic [`RV32_DATA_W-1:0]    store_data_m,
    input  logic [2:0]                 funct3_m,
    input  logic                       mem_write_m,

    output logic [`RV32_ADDR_W-1:0]    dmem_addr_m,   // byte address
    output logic [`RV32_DATA_W-1:0]    dmem_wdata_m,
    output logic [`RV32_BYTE_EN_W-1:0] dmem_wstrb_m
);

    // funct3 encodings of the stores
    localparam logic [2:0] SB = 3'b000;
    localparam logic [2:0] SH = 3'b001;
    localparam logic [2:0] SW = 3'b010;

    assign dmem_addr_m = ex_result_m;

    // Data is replicated across the word; the strobes pick the lanes.
    // Misaligned SH/SW ignore the low address bits (no trap yet).
    always_comb begin
        dmem_wdata_m = store_data_m;
        dmem_wstrb_m = '0;

        case (funct3_m)
            SB: begin
                dmem_wdata_m = {4{store_data_m[7:0]}};
                if (mem_write_m)
                    dmem_wstrb_m = 4'b0001 << ex_result_m[1:0];
            end
            SH: begin
                dmem_wdata_m = {2{store_data_m[15:0]}};
                if (mem_write_m)
                    dmem_wstrb_m = ex_result_m[1] ? 4'b1100 : 4'b0011;
            end
            SW: begin
                if (mem_write_m)
                    dmem_wstrb_m = 4'b1111;
            end
            default: ;
        endcase
    end

endmodule
