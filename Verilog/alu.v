
`include "rv32i_defines.vh"

module alu (
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [3:0] alu_ctrl,
    output reg [31:0] alu_result
);

    always @(*) begin

        case (alu_ctrl)

            `ALU_ADD:
                alu_result = a + b;

            `ALU_SUB:
                alu_result = a - b;

            `ALU_AND:
                alu_result = a & b;

            `ALU_OR:
                alu_result = a | b;

            `ALU_XOR:
                alu_result = a ^ b;

            `ALU_SLL:
                alu_result = a << b[4:0];

            `ALU_SRL:
                alu_result = a >> b[4:0];

            `ALU_SRA:
                alu_result = $signed(a) >>> b[4:0];

            `ALU_SLT:
                alu_result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;

            `ALU_SLTU:
                alu_result = (a < b) ? 32'd1 : 32'd0;

            `ALU_PASS_B:
                alu_result = b;

            default:
                alu_result = 32'd0;

        endcase

    end

endmodule
