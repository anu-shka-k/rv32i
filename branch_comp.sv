`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 18:04:23
// Design Name: 
// Module Name: branch_comp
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

// Branch comparator (execute stage, combinational).
// Takes the forwarded register values. ex_stage must gate branch_taken_e
// with is_branch_e, since funct3 means other things in other instructions.
module branch_comp (
    input  logic [`RV32_DATA_W-1:0] fw_rs1_data_e,
    input  logic [`RV32_DATA_W-1:0] fw_rs2_data_e,
    input  logic [2:0]              funct3_e,

    output logic                    branch_taken_e
);

    // funct3 encodings of the conditional branches
    localparam logic [2:0] BEQ  = 3'b000;
    localparam logic [2:0] BNE  = 3'b001;
    localparam logic [2:0] BLT  = 3'b100;
    localparam logic [2:0] BGE  = 3'b101;
    localparam logic [2:0] BLTU = 3'b110;
    localparam logic [2:0] BGEU = 3'b111;

    // Three comparators; the other conditions are their inverses
    logic eq, lt, ltu;

    assign eq  = (fw_rs1_data_e == fw_rs2_data_e);
    assign lt  = ($signed(fw_rs1_data_e) < $signed(fw_rs2_data_e));
    assign ltu = (fw_rs1_data_e < fw_rs2_data_e);

    always_comb begin
        case (funct3_e)
            BEQ:     branch_taken_e = eq;
            BNE:     branch_taken_e = !eq;
            BLT:     branch_taken_e = lt;
            BGE:     branch_taken_e = !lt;
            BLTU:    branch_taken_e = ltu;
            BGEU:    branch_taken_e = !ltu;
            default: branch_taken_e = 1'b0;
        endcase
    end

endmodule
