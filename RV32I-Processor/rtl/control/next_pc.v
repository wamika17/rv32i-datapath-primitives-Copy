
module next_pc (
    input  wire [31:0] pc,
    input  wire [31:0] rs1_data,
    input  wire [31:0] imm,
    input  wire        jalr,
    input  wire        jump,
    input  wire        branch_taken,

    output wire [31:0] pc_plus4,
    output wire [31:0] pc_next
);

    wire [31:0] pc_imm;
    wire [31:0] jalr_sum;
    wire [31:0] jalr_target;

    wire [31:0] branch_or_seq;
    wire [31:0] jump_or_previous;

    // Calculate PC + 4
    adder add_pc4 (
        .a(pc),
        .b(32'd4),
        .sum(pc_plus4)
    );

    // Calculate PC + immediate
    adder add_pc_imm (
        .a(pc),
        .b(imm),
        .sum(pc_imm)
    );

    // Calculate rs1 + immediate for JALR
    adder add_jalr (
        .a(rs1_data),
        .b(imm),
        .sum(jalr_sum)
    );

    // JALR target: force bit 0 to zero
    assign jalr_target = {jalr_sum[31:1], 1'b0};

    // First select branch target or sequential PC
    mux2 #(.WIDTH(32)) mux_branch (
        .a(pc_plus4),
        .b(pc_imm),
        .sel(branch_taken),
        .y(branch_or_seq)
    );

    // Then select JAL target if jump is asserted
    mux2 #(.WIDTH(32)) mux_jump (
        .a(branch_or_seq),
        .b(pc_imm),
        .sel(jump),
        .y(jump_or_previous)
    );

    // JALR has the highest priority
    mux2 #(.WIDTH(32)) mux_jalr (
        .a(jump_or_previous),
        .b(jalr_target),
        .sel(jalr),
        .y(pc_next)
    );

endmodule
