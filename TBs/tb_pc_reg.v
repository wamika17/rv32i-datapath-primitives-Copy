
`timescale 1ns/1ps

module tb_pc_reg;
    reg clk;
    reg rst;
    reg [31:0] pc_next;
    wire [31:0] pc;
    pc_reg #(
        .RESET_VECTOR(32'h00001000)
    ) uut (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
    );
    always #5 clk = ~clk;
    initial begin

        $dumpfile("Simulations/pc_reg.vcd");
        $dumpvars(0, tb_pc_reg);
        clk = 0;
        rst = 0;
        pc_next = 32'h00000000;
        #2 rst = 1;
        #5;
        rst = 0;
        pc_next = 32'h00001004;
        #10;
        pc_next = 32'h00001008;
        #10;
        pc_next = 32'h00002000;
        #10;
        pc_next = 32'h00002004;
        #10;
        $finish;
    end
    initial begin
        $monitor("Time=%0t clk=%b rst=%b pc_next=%h pc=%h",
                 $time, clk, rst, pc_next, pc);
    end

endmodule
