`timescale 1ns/1ps

module tb_p3_fibonacci;

    reg clk = 0;
    reg rst = 1;

    wire [31:0] pc, mem_addr, mem_wdata, mem_rdata;
    wire mem_read, mem_write;
    wire [3:0] mem_wstrb;

    integer i;
    integer pass_count = 0;
    integer fail_count = 0;

    reg [31:0] expected [0:14];

    rv32i_top #(
        .INIT_FILE("Assignment_3/programs/P3_fibonacci.hex")
    ) dut (
        .clk(clk), .rst(rst), .pc(pc),
        .mem_addr(mem_addr), .mem_read(mem_read),
        .mem_write(mem_write), .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    initial begin
        expected[0]=0;
        expected[1]=1;
        expected[2]=1;
        expected[3]=2;
        expected[4]=3;
        expected[5]=5;
        expected[6]=8;
        expected[7]=13;
        expected[8]=21;
        expected[9]=34;
        expected[10]=55;
        expected[11]=89;
        expected[12]=144;
        expected[13]=233;
        expected[14]=377;

        for (i = 0; i < 1024; i = i + 1)
            dut.u_dmem.mem[i] = 0;

        $dumpfile("Assignment_3/simulations/P3_fibonacci.vcd");
        $dumpvars(0, tb_p3_fibonacci);

        #12 rst = 0;

        repeat (115) @(posedge clk);
        #1;

        for (i = 0; i < 15; i = i + 1) begin
            if (dut.u_dmem.mem[16+i] === expected[i]) begin
                $display("PASS: Fibonacci[%0d] = %0d", i, expected[i]);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: Fibonacci[%0d], expected %0d, got %0d",
                    i, expected[i], dut.u_dmem.mem[16+i]);
                fail_count = fail_count + 1;
            end
        end

        if (dut.u_core.u_regfile.regs[10] == 15) begin
            $display("PASS: x10 contains count 15");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: x10 = %0d", dut.u_core.u_regfile.regs[10]);
            fail_count = fail_count + 1;
        end

        if (pc == 48) begin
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
