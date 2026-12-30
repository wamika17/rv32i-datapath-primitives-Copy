
`include "rv32i_defines.vh"

module alu_decoder (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    input  wire       opcode_5,
    output reg  [3:0] alu_ctrl
);

    localparam ALUOP_ADD    = 2'b00;
    localparam ALUOP_PASSB  = 2'b01;
    localparam ALUOP_FUNCT  = 2'b10;

    always @(*) begin

        // Safe default
        alu_ctrl = `ALU_ADD;

        case (alu_op)

            // Main decoder explicitly requests ADD
            ALUOP_ADD: begin
                alu_ctrl = `ALU_ADD;
            end

            // Main decoder explicitly requests PASS_B
            ALUOP_PASSB: begin
                alu_ctrl = `ALU_PASS_B;
            end

            // Decode instruction function fields
            ALUOP_FUNCT: begin

                case (funct3)

                    3'b000: begin
                        if (opcode_5 && funct7_5)
                            alu_ctrl = `ALU_SUB;
                        else
                            alu_ctrl = `ALU_ADD;
                    end

                    3'b001: alu_ctrl = `ALU_SLL;

                    3'b010: alu_ctrl = `ALU_SLT;

                    3'b011: alu_ctrl = `ALU_SLTU;

                    3'b100: alu_ctrl = `ALU_XOR;

                    3'b101: begin
                        if (funct7_5)
                            alu_ctrl = `ALU_SRA;
                        else
                            alu_ctrl = `ALU_SRL;
                    end

                    3'b110: alu_ctrl = `ALU_OR;

                    3'b111: alu_ctrl = `ALU_AND;

                    default: alu_ctrl = `ALU_ADD;

                endcase
            end

            default: begin
                alu_ctrl = `ALU_ADD;
            end

        endcase
    end

endmodule
