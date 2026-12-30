`timescale 1ns/1ps

module tb_p1_array_sum;

    reg clk = 0;
    reg rst = 1;

    wire [31:0] pc, mem_addr, mem_wdata, mem_rdata;
    wire mem_read, mem_write;
    wire [3:0] mem_wstrb;

    integer i;
    integer pass_count = 0;
    integer fail_count = 0;

    rv32i_top #(
        .INIT_FILE("Assignment_3/programs/P1_array_sum.hex")
    ) dut (
        .clk(clk), .rst(rst), .pc(pc),
        .mem_addr(mem_addr), .mem_read(mem_read),
        .mem_write(mem_write), .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            dut.u_dmem.mem[i] = 0;

        for (i = 0; i < 10; i = i + 1)
            dut.u_dmem.mem[i] = i + 1;

        $dumpfile("Assignment_3/simulations/P1_array_sum.vcd");
        $dumpvars(0, tb_p1_array_sum);

        #12 rst = 0;

        // 3 setup instructions + 10 iterations x 5 instructions
        repeat (53) @(posedge clk);
        #1;

        if (dut.u_core.u_regfile.regs[10] == 32'd55) begin
            $display("PASS: Array sum = 55");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: x10 = %0d", dut.u_core.u_regfile.regs[10]);
            fail_count = fail_count + 1;
        end

        if (pc == 32) begin
            $display("PASS: Program reached done loop");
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
