`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:15:14
// Design Name: 
// Module Name: forwarding_unit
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

// Forwarding unit (combinational): picks the newest value of each EX source
// register. MEM beats WB because it holds the younger result.
// A load in MEM never needs forwarding here: the load-use stall ensures a
// dependent instruction reaches EX only once the load is in WB.
module forwarding_unit (
    input  logic [`RV32_REG_ADDR_W-1:0] rs1_addr_e,
    input  logic [`RV32_REG_ADDR_W-1:0] rs2_addr_e,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_m,
    input  logic                        reg_write_m,
    input  logic [`RV32_REG_ADDR_W-1:0] rd_addr_w,
    input  logic                        reg_write_w,

    output logic [1:0]                  fw_a_sel,
    output logic [1:0]                  fw_b_sel
);

    // x0 is never forwarded: it must always read as zero
    logic valid_m, valid_w;
    assign valid_m = reg_write_m && (rd_addr_m != '0);
    assign valid_w = reg_write_w && (rd_addr_w != '0);

    always_comb begin
        if (valid_m && (rd_addr_m == rs1_addr_e))
            fw_a_sel = `RV32_FW_MEM;
        else if (valid_w && (rd_addr_w == rs1_addr_e))
            fw_a_sel = `RV32_FW_WB;
        else
            fw_a_sel = `RV32_FW_NONE;
    end

    always_comb begin
        if (valid_m && (rd_addr_m == rs2_addr_e))
            fw_b_sel = `RV32_FW_MEM;
        else if (valid_w && (rd_addr_w == rs2_addr_e))
            fw_b_sel = `RV32_FW_WB;
        else
            fw_b_sel = `RV32_FW_NONE;
    end

endmodule
