`timescale 1ns/1ps

module tb_rv32i_top;

    reg clk;
    reg rst;

    wire [31:0] pc;
    wire [31:0] mem_addr;
    wire mem_read;
    wire mem_write;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;
    wire [31:0] mem_rdata;

    integer pass_count;
    integer fail_count;
    integer i;

    rv32i_top #(
        .INIT_FILE("Assignment_3/programs/top_test.hex")
    ) dut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .mem_addr(mem_addr),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [255:0] message;
        begin
            if (condition) begin
                $display("PASS: %0s", message);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", message);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        pass_count = 0;
        fail_count = 0;

        for (i = 0; i < 1024; i = i + 1)
            dut.u_dmem.mem[i] = 0;

        $dumpfile("Assignment_3/simulations/rv32i_top.vcd");
        $dumpvars(0, tb_rv32i_top);

        #12;
        rst = 0;

        // Execute ADDI, SW and LW
        repeat (3) @(posedge clk);
        #1;

        check(dut.u_core.u_regfile.regs[1] == 32'h00000055,
              "ADDI: x1 = 0x55");

        check(dut.u_dmem.mem[0] == 32'h00000055,
              "SW: data memory stores 0x55");

        check(dut.u_core.u_regfile.regs[2] == 32'h00000055,
              "LW: x2 reads 0x55");

        check(pc == 32'h0000000C,
              "Program counter reaches address 0x0C");

        check(dut.u_imem.mem[0] == 32'h05500093,
              "Instruction memory contains program instruction");

        check(dut.u_dmem.mem[0] == 32'h00000055,
              "Data memory is separate from instruction memory");

        check(dut.u_core.u_regfile.regs[0] == 32'h00000000,
              "Register x0 remains zero");

        $display("--------------------------------");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;
    end

endmodule
