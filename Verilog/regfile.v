
module regfile (
    input wire clk,
    input wire rst,

    input wire reg_write,

    input wire [4:0] rs1_addr,
    input wire [4:0] rs2_addr,
    input wire [4:0] rd_addr,

    input wire [31:0] rd_data,

    output reg [31:0] rs1_data,
    output reg [31:0] rs2_data
);

    reg [31:0] regs [0:31];

    integer i;

    // Synchronous write and reset
    always @(posedge clk) begin

        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end

        else if (reg_write && rd_addr != 5'd0) begin
            regs[rd_addr] <= rd_data;
        end

    end

    // Combinational read ports
    always @(*) begin

        if (rs1_addr == 5'd0)
            rs1_data = 32'd0;
        else
            rs1_data = regs[rs1_addr];

        if (rs2_addr == 5'd0)
            rs2_data = 32'd0;
        else
            rs2_data = regs[rs2_addr];

    end

endmodule
