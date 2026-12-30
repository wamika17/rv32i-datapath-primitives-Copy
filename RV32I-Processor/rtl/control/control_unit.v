
module control_unit (
    input  wire [31:0] instr,

    output reg        reg_write,
    output reg [2:0]  imm_src,
    output reg        alu_src_a,
    output reg        alu_src_b,
    output reg        mem_write,
    output reg        mem_read,
    output reg [1:0]  result_src,
    output reg        branch,
    output reg        jump,
    output reg        jalr,
    output reg [1:0]  alu_op
);

    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;
    localparam OP_FENCE  = 7'b0001111;
    localparam OP_SYSTEM = 7'b1110011;

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    localparam ALUOP_ADD    = 2'b00;
    localparam ALUOP_PASS_B = 2'b01;
    localparam ALUOP_FUNCT  = 2'b10;

    localparam RES_ALU = 2'b00;
    localparam RES_MEM = 2'b01;
    localparam RES_PC4 = 2'b10;

    always @(*) begin

        reg_write  = 0;
        imm_src    = IMM_I;
        alu_src_a  = 0;
        alu_src_b  = 0;
        mem_write  = 0;
        mem_read   = 0;
        result_src = RES_ALU;
        branch     = 0;
        jump       = 0;
        jalr       = 0;
        alu_op     = ALUOP_ADD;

        case (instr[6:0])

            OP_RTYPE: begin
                reg_write = 1;
                alu_op = ALUOP_FUNCT;
            end

            OP_ITYPE: begin
                reg_write = 1;
                imm_src = IMM_I;
                alu_src_b = 1;
                alu_op = ALUOP_FUNCT;
            end

            OP_LOAD: begin
                reg_write = 1;
                imm_src = IMM_I;
                alu_src_b = 1;
                mem_read = 1;
                result_src = RES_MEM;
                alu_op = ALUOP_ADD;
            end

            OP_STORE: begin
                imm_src = IMM_S;
                alu_src_b = 1;
                mem_write = 1;
                alu_op = ALUOP_ADD;
            end

            OP_BRANCH: begin
                imm_src = IMM_B;
                branch = 1;
                alu_op = ALUOP_ADD;
            end

            OP_JAL: begin
                reg_write = 1;
                imm_src = IMM_J;
                alu_src_b = 1;
                result_src = RES_PC4;
                jump = 1;
            end

            OP_JALR: begin
                reg_write = 1;
                imm_src = IMM_I;
                alu_src_b = 1;
                result_src = RES_PC4;
                jump = 1;
                jalr = 1;
            end

            OP_LUI: begin
                reg_write = 1;
                imm_src = IMM_U;
                alu_src_b = 1;
                alu_op = ALUOP_PASS_B;
            end

            OP_AUIPC: begin
                reg_write = 1;
                imm_src = IMM_U;
                alu_src_a = 1;
                alu_src_b = 1;
                alu_op = ALUOP_ADD;
            end

            OP_FENCE,
            OP_SYSTEM: begin
                // Keep all safe defaults
            end

            default: begin
                // Unknown opcode acts as NOP
            end

        endcase
    end

endmodule
