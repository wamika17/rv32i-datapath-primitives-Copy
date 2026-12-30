`timescale 1ns/1ps

module tb_p2_gcd;

    reg clk = 0;
    reg rst = 1;

    wire [31:0] pc, mem_addr, mem_wdata, mem_rdata;
    wire mem_read, mem_write;
    wire [3:0] mem_wstrb;

    integer pass_count = 0;
    integer fail_count = 0;

    rv32i_top #(
        .INIT_FILE("Assignment_3/programs/P2_gcd.hex")
    ) dut (
        .clk(clk), .rst(rst), .pc(pc),
        .mem_addr(mem_addr), .mem_read(mem_read),
        .mem_write(mem_write), .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("Assignment_3/simulations/P2_gcd.vcd");
        $dumpvars(0, tb_p2_gcd);

        #12 rst = 0;

        repeat (60) @(posedge clk);
        #1;

        if (dut.u_core.u_regfile.regs[10] == 32'd21) begin
            $display("PASS: GCD = 21");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: x10 = %0d", dut.u_core.u_regfile.regs[10]);
            fail_count = fail_count + 1;
        end

        if (pc == 32'd36) begin
            $display("PASS: Program reached stop loop");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: PC = %h", pc);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("PASS = %0d | FAIL = %0d", pass_count, fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule
