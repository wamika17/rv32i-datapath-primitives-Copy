
`include "rv32i_defines.vh"

module rv32i_core (
    input  wire        clk,
    input  wire        rst,

    // External instruction memory interface
    output wire [31:0] pc,
    input  wire [31:0] instr,

    // External data memory interface
    output wire [31:0] mem_addr,
    output wire        mem_read,
    output wire        mem_write,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,
    input  wire [31:0] mem_rdata
);

    // ---------------------------------------------------------
    // 1. Instruction field extraction
    // ---------------------------------------------------------
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    // ---------------------------------------------------------
    // 2. Control signals
    // ---------------------------------------------------------
    wire        reg_write;
    wire [2:0]  imm_src;
    wire        alu_src_a;
    wire        alu_src_b;
    wire [1:0]  result_src;
    wire        branch;
    wire        jump;
    wire        jalr;
    wire [1:0]  alu_op;

   control_unit u_control (
    .instr      (instr),
    .reg_write  (reg_write),
    .imm_src    (imm_src),
    .alu_src_a  (alu_src_a),
    .alu_src_b  (alu_src_b),
    .mem_write  (mem_write),
    .mem_read   (mem_read),
    .result_src (result_src),
    .branch     (branch),
    .jump       (jump),
    .jalr       (jalr),
    .alu_op     (alu_op)
);

    // ---------------------------------------------------------
    // 3. Program counter and PC+4
    // ---------------------------------------------------------
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;

    pc_reg u_pc (
        .clk      (clk),
        .rst      (rst),
        .pc_next  (pc_next),
        .pc       (pc)
    );

    // ---------------------------------------------------------
    // 4. Register file
    // ---------------------------------------------------------
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;

    regfile u_regfile (
        .clk       (clk),
        .rst       (rst),
        .reg_write (reg_write),
        .rs1_addr  (rs1),
        .rs2_addr  (rs2),
        .rd_addr   (rd),
        .rd_data   (rd_data),
        .rs1_data  (rs1_data),
        .rs2_data  (rs2_data)
    );

    // ---------------------------------------------------------
    // 5. Immediate generator
    // ---------------------------------------------------------
    wire [31:0] imm;

    imm_gen u_imm_gen (
        .instr   (instr),
        .imm_src (imm_src),
        .imm     (imm)
    );

    // ---------------------------------------------------------
    // 6. ALU operand selection
    // alu_src_a: 0 = rs1, 1 = PC
    // alu_src_b: 0 = rs2, 1 = immediate
    // ---------------------------------------------------------
    wire [31:0] alu_a;
    wire [31:0] alu_b;

    mux2 #(.WIDTH(32)) u_alu_src_a (
        .a   (rs1_data),
        .b   (pc),
        .sel (alu_src_a),
        .y   (alu_a)
    );

    mux2 #(.WIDTH(32)) u_alu_src_b (
        .a   (rs2_data),
        .b   (imm),
        .sel (alu_src_b),
        .y   (alu_b)
    );

    // ---------------------------------------------------------
    // 7. ALU decoder and ALU
    // ---------------------------------------------------------
    wire [3:0]  alu_ctrl;
    wire [31:0] alu_result;

    alu_decoder u_alu_decoder (
        .alu_op    (alu_op),
        .funct3    (funct3),
        .funct7_5  (funct7[5]),
        .opcode_5  (opcode[5]),
        .alu_ctrl  (alu_ctrl)
    );

    alu u_alu (
    .a         (alu_a),
    .b         (alu_b),
    .alu_ctrl  (alu_ctrl),
    .alu_result(alu_result)
);

    // ---------------------------------------------------------
    // 8. Branch decision
    // ---------------------------------------------------------
    wire branch_taken;

    branch_unit u_branch_unit (
        .branch       (branch),
        .funct3       (funct3),
        .rs1          (rs1_data),
        .rs2          (rs2_data),
        .branch_taken (branch_taken)
    );

    // ---------------------------------------------------------
    // 9. Load/store unit
    // ---------------------------------------------------------
    wire [31:0] load_data;

    assign mem_addr = {alu_result[31:2], 2'b00};

    lsu u_lsu (
        .mem_write  (mem_write),
        .funct3     (funct3),
        .addr_lsb   (alu_result[1:0]),
        .store_data (rs2_data),
        .mem_rdata  (mem_rdata),
        .mem_wdata  (mem_wdata),
        .wstrb      (mem_wstrb),
        .load_data  (load_data)
    );

    // ---------------------------------------------------------
    // 10. Writeback selection
    // result_src:
    // 00 = ALU result
    // 01 = Load data
    // 10 = PC + 4
    // 11 = zero
    // ---------------------------------------------------------
    mux4 #(.WIDTH(32)) u_writeback_mux (
        .a    (alu_result),
        .b    (load_data),
        .c    (pc_plus4),
        .d    (32'd0),
        .sel  (result_src),
        .y    (rd_data)
    );

    // ---------------------------------------------------------
    // 11. Next PC logic
    // Priority: JALR > JAL > taken branch > sequential
    // ---------------------------------------------------------
    next_pc u_next_pc (
        .pc           (pc),
        .rs1_data     (rs1_data),
        .imm          (imm),
        .jalr         (jalr),
        .jump         (jump),
        .branch_taken (branch_taken),
        .pc_plus4     (pc_plus4),
        .pc_next      (pc_next)
    );

endmodule
