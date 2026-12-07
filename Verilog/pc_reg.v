
module pc_reg #(
    parameter [31:0] RESET_VECTOR = 32'h00000000
)(
    input wire clk,
    input wire rst,
    input wire [31:0] pc_next,
    output reg [31:0] pc
);

    always @(posedge clk or posedge rst) begin

        if (rst)
            pc <= RESET_VECTOR;

        else
            pc <= pc_next;

    end

endmodule
