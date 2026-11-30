`ifndef RV32I_MACROS_SVH
`define RV32I_MACROS_SVH

`define RV32_DATA_W     32
`define RV32_ADDR_W     32
`define RV32_REG_ADDR_W 5
`define RV32_BYTE_EN_W  4
`define RV32_NOP        32'h0000_0013  // ADDI x0, x0, 0
`define RV32_RESET_PC   32'h0000_0000

`define RV32_IMM_TYPE_W 3
`define RV32_IMM_I      3'd0
`define RV32_IMM_S      3'd1
`define RV32_IMM_B      3'd2
`define RV32_IMM_U      3'd3
`define RV32_IMM_J      3'd4

// Major opcodes
`define RV32_OPC_LUI      7'b0110111
`define RV32_OPC_AUIPC    7'b0010111
`define RV32_OPC_JAL      7'b1101111
`define RV32_OPC_JALR     7'b1100111
`define RV32_OPC_BRANCH   7'b1100011
`define RV32_OPC_LOAD     7'b0000011
`define RV32_OPC_STORE    7'b0100011
`define RV32_OPC_OP_IMM   7'b0010011
`define RV32_OPC_OP       7'b0110011
`define RV32_OPC_MISC_MEM 7'b0001111
`define RV32_OPC_SYSTEM   7'b1110011

// ALU operations: {instr[30], funct3}
`define RV32_ALU_OP_W     4
`define RV32_ALU_ADD      4'b0000
`define RV32_ALU_SUB      4'b1000
`define RV32_ALU_SLL      4'b0001
`define RV32_ALU_SLT      4'b0010
`define RV32_ALU_SLTU     4'b0011
`define RV32_ALU_XOR      4'b0100
`define RV32_ALU_SRL      4'b0101
`define RV32_ALU_SRA      4'b1101
`define RV32_ALU_OR       4'b0110
`define RV32_ALU_AND      4'b0111

// ALU operand selects
`define RV32_ALU_A_RS1    2'd0
`define RV32_ALU_A_PC     2'd1
`define RV32_ALU_A_ZERO   2'd2
`define RV32_ALU_B_RS2    1'b0
`define RV32_ALU_B_IMM    1'b1

// Forwarding selects
`define RV32_FW_NONE 2'b00
`define RV32_FW_MEM  2'b01
`define RV32_FW_WB   2'b10

// Standard synchronous clock + active-high reset ports
`define RV32_CLK_RST_PORTS \
    input  logic clk, \
    input  logic rst

// Standard pipeline register control pins
`define RV32_PIPE_CTRL_PORTS \
    input  logic en, \
    input  logic flush

`endif