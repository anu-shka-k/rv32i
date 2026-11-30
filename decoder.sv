`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 17:59:30
// Design Name: 
// Module Name: decoder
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

// Instruction decoder (decode stage, combinational).
// Unsupported or reserved encodings, FENCE, ECALL and EBREAK all execute
// as NOPs. There is no trap support yet.
module decoder (
    input  logic [`RV32_DATA_W-1:0]     instr_d,

    output logic [`RV32_IMM_TYPE_W-1:0] imm_type_d,
    output logic [`RV32_REG_ADDR_W-1:0] rs1_addr_d,
    output logic [`RV32_REG_ADDR_W-1:0] rs2_addr_d,
    output logic [`RV32_REG_ADDR_W-1:0] rd_addr_d,
    output logic [2:0]                  funct3_d,
    output logic                        uses_rs1_d,
    output logic                        uses_rs2_d,
    output logic [`RV32_ALU_OP_W-1:0]   alu_op_d,
    output logic [1:0]                  alu_a_sel_d,
    output logic                        alu_b_sel_d,
    output logic                        is_branch_d,
    output logic                        is_jal_d,
    output logic                        is_jalr_d,
    output logic                        mem_read_d,
    output logic                        mem_write_d,
    output logic                        reg_write_d,
    output logic                        mem_to_reg_d
);

    logic [6:0] opcode;
    logic [6:0] funct7;

    assign opcode     = instr_d[6:0];
    assign funct7     = instr_d[31:25];
    assign funct3_d   = instr_d[14:12];
    assign rs1_addr_d = instr_d[19:15];
    assign rs2_addr_d = instr_d[24:20];
    assign rd_addr_d  = instr_d[11:7];

    always_comb begin
        // Defaults describe an instruction with no side effects
        imm_type_d   = `RV32_IMM_I;
        uses_rs1_d   = 1'b0;
        uses_rs2_d   = 1'b0;
        alu_op_d     = `RV32_ALU_ADD;
        alu_a_sel_d  = `RV32_ALU_A_RS1;
        alu_b_sel_d  = `RV32_ALU_B_IMM;
        is_branch_d  = 1'b0;
        is_jal_d     = 1'b0;
        is_jalr_d    = 1'b0;
        mem_read_d   = 1'b0;
        mem_write_d  = 1'b0;
        reg_write_d  = 1'b0;
        mem_to_reg_d = 1'b0;

        case (opcode)
            `RV32_OPC_LUI: begin
                imm_type_d  = `RV32_IMM_U;
                alu_a_sel_d = `RV32_ALU_A_ZERO;
                reg_write_d = 1'b1;
            end

            `RV32_OPC_AUIPC: begin
                imm_type_d  = `RV32_IMM_U;
                alu_a_sel_d = `RV32_ALU_A_PC;
                reg_write_d = 1'b1;
            end

            // ALU computes the target (PC + imm); rd gets PC + 4 in EX
            `RV32_OPC_JAL: begin
                imm_type_d  = `RV32_IMM_J;
                alu_a_sel_d = `RV32_ALU_A_PC;
                is_jal_d    = 1'b1;
                reg_write_d = 1'b1;
            end

            // ALU computes the target (rs1 + imm)
            `RV32_OPC_JALR: begin
                if (funct3_d == 3'b000) begin
                    uses_rs1_d  = 1'b1;
                    is_jalr_d   = 1'b1;
                    reg_write_d = 1'b1;
                end
            end

            // ALU computes the target; branch_comp compares rs1 and rs2
            `RV32_OPC_BRANCH: begin
                if (funct3_d != 3'b010 && funct3_d != 3'b011) begin
                    imm_type_d  = `RV32_IMM_B;
                    alu_a_sel_d = `RV32_ALU_A_PC;
                    uses_rs1_d  = 1'b1;
                    uses_rs2_d  = 1'b1;
                    is_branch_d = 1'b1;
                end
            end

            `RV32_OPC_LOAD: begin
                // LB, LH, LW, LBU, LHU
                if (funct3_d inside {3'b000, 3'b001, 3'b010,
                                     3'b100, 3'b101}) begin
                    uses_rs1_d   = 1'b1;
                    mem_read_d   = 1'b1;
                    reg_write_d  = 1'b1;
                    mem_to_reg_d = 1'b1;
                end
            end

            `RV32_OPC_STORE: begin
                // SB, SH, SW
                if (funct3_d inside {3'b000, 3'b001, 3'b010}) begin
                    imm_type_d  = `RV32_IMM_S;
                    uses_rs1_d  = 1'b1;
                    uses_rs2_d  = 1'b1;
                    mem_write_d = 1'b1;
                end
            end

            `RV32_OPC_OP_IMM: begin
                // Shifts constrain funct7; other operations use it as imm
                if ((funct3_d != 3'b001 && funct3_d != 3'b101) ||
                    (funct7 == 7'b0000000) ||
                    (funct7 == 7'b0100000 && funct3_d == 3'b101)) begin
                    uses_rs1_d  = 1'b1;
                    reg_write_d = 1'b1;
                    // instr[30] matters only for SRLI/SRAI
                    alu_op_d    = {(funct3_d == 3'b101) && instr_d[30],
                                   funct3_d};
                end
            end

            `RV32_OPC_OP: begin
                if ((funct7 == 7'b0000000) ||
                    (funct7 == 7'b0100000 &&
                     (funct3_d == 3'b000 || funct3_d == 3'b101))) begin
                    uses_rs1_d  = 1'b1;
                    uses_rs2_d  = 1'b1;
                    alu_b_sel_d = `RV32_ALU_B_RS2;
                    reg_write_d = 1'b1;
                    alu_op_d    = {instr_d[30], funct3_d};
                end
            end

            // FENCE is a NOP on this single-hart, in-order core
            `RV32_OPC_MISC_MEM: ;

            // ECALL / EBREAK: NOP until traps are added
            `RV32_OPC_SYSTEM: ;

            default: ;
        endcase
    end

endmodule