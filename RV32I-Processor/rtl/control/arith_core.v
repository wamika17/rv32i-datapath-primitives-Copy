
module arith_core (
    input wire clk,
    input wire rst
);

    // Program counter and instruction
    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] instr;

    // Register file
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;

    // Immediate generator
    wire [31:0] imm;
    wire [2:0] imm_src;

    // Control signals
    wire reg_write;
    wire alu_src_a;
    wire alu_src_b;
    wire mem_write;
    wire mem_read;
    wire [1:0] result_src;
    wire branch;
    wire jump;
    wire jalr;
    wire [1:0] alu_op;

    // ALU
    wire [31:0] alu_a;
    wire [31:0] alu_b;
    wire [3:0] alu_ctrl;
    wire [31:0] alu_result;

    // PC always increments by 4
    adder pc_increment (
        .a(pc),
        .b(32'd4),
        .sum(pc_plus4)
    );

    pc_reg pc_register (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_plus4),
        .pc(pc)
    );

    // Instruction memory
    imem #(
        .DEPTH(256),
        .INIT_FILE("Assignment_2/programs/arith.hex")
    ) imem (
        .addr(pc),
        .instr(instr)
    );

    // Main control decoder
    control_unit control (
        .instr(instr),
        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .alu_op(alu_op)
    );

    // Register file
    regfile regfile (
        .clk(clk),
        .rst(rst),
        .reg_write(reg_write),
        .rs1_addr(instr[19:15]),
        .rs2_addr(instr[24:20]),
        .rd_addr(instr[11:7]),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // Immediate generator
    imm_gen immediate_generator (
        .instr(instr),
        .imm_src(imm_src),
        .imm(imm)
    );

    // ALU operand selection
    mux2 #(.WIDTH(32)) alu_input_a_mux (
        .a(rs1_data),
        .b(pc),
        .sel(alu_src_a),
        .y(alu_a)
    );

    mux2 #(.WIDTH(32)) alu_input_b_mux (
        .a(rs2_data),
        .b(imm),
        .sel(alu_src_b),
        .y(alu_b)
    );

    // ALU control decoder
    alu_decoder decoder (
        .alu_op(alu_op),
        .funct3(instr[14:12]),
        .funct7_5(instr[30]),
        .opcode_5(instr[5]),
        .alu_ctrl(alu_ctrl)
    );

    // Arithmetic and logical operations
    alu arithmetic_logic_unit (
        .a(alu_a),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .alu_result(alu_result)
    );

    // Q6 supports ALU writeback only
    assign rd_data = alu_result;

endmodule
