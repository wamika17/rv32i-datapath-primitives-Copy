
`timescale 1ns/1ps

module tb_rv32i #(
    parameter INIT_FILE = "Assignment_3/programs/P1_array_sum.hex",
    parameter MAX_CYCLES = 500
);

    reg clk = 0;
    reg rst = 1;

    wire [31:0] pc, mem_addr, mem_wdata, mem_rdata;
    wire mem_read, mem_write;
    wire [3:0] mem_wstrb;

    reg [31:0] expected_regs [0:31];
    reg [31:0] expected_mem [0:9];

    integer i, cycles;
    integer pass_count = 0;
    integer fail_count = 0;

    reg [31:0] previous_pc;
    integer stable_count = 0;
    reg completed = 0;

    rv32i_top #(.INIT_FILE(INIT_FILE)) dut (
        .clk(clk), .rst(rst), .pc(pc),
        .mem_addr(mem_addr), .mem_read(mem_read),
        .mem_write(mem_write), .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            expected_regs[i] = 0;

        expected_regs[5] = 40;
        expected_regs[6] = 0;
        expected_regs[7] = 10;
        expected_regs[10] = 55;

        for (i = 0; i < 10; i = i + 1)
            expected_mem[i] = i + 1;

        // Initialise data memory
        for (i = 0; i < 1024; i = i + 1)
            dut.u_dmem.mem[i] = 0;

        for (i = 0; i < 10; i = i + 1)
            dut.u_dmem.mem[i] = i + 1;

        $dumpfile("Assignment_3/simulations/tb_rv32i.vcd");
        $dumpvars(0, tb_rv32i);

        // Synchronous reset
        repeat (2) @(posedge clk);
        #1 rst = 0;

        // Completion detection with timeout
        previous_pc = 32'hFFFFFFFF;

        begin : completion_check
            for (cycles = 1; cycles <= MAX_CYCLES; cycles = cycles + 1) begin
                @(posedge clk);
                #1;

                if (pc == previous_pc)
                    stable_count = stable_count + 1;
                else
                    stable_count = 0;

                previous_pc = pc;

                if (stable_count >= 3) begin
                    completed = 1;
                    $display("PROGRAM COMPLETED at PC = %h", pc);
                    disable completion_check;
                end
            end
        end

        if (!completed) begin
            $display("FAIL: PROGRAM TIMEOUT");
            $fatal(1, "TEST FAILED");
        end

        // Register checks
        $display("\n--- REGISTER CHECKS ---");
        for (i = 0; i < 32; i = i + 1) begin
            if (dut.u_core.u_regfile.regs[i] === expected_regs[i]) begin
                $display("PASS: x%0d", i);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: x%0d expected %h got %h",
                    i, expected_regs[i], dut.u_core.u_regfile.regs[i]);
                fail_count = fail_count + 1;
            end
        end

        // Memory checks
        $display("\n--- MEMORY CHECKS ---");
        for (i = 0; i < 10; i = i + 1) begin
            if (dut.u_dmem.mem[i] === expected_mem[i]) begin
                $display("PASS: MEM[%0d]", i);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: MEM[%0d] expected %h got %h",
                    i, expected_mem[i], dut.u_dmem.mem[i]);
                fail_count = fail_count + 1;
            end
        end

        $display("\n==============================");
        $display("CYCLES: %0d", cycles);
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        $display("==============================");

        if (fail_count == 0)
            $display("OVERALL RESULT: PASS");
        else
            $display("OVERALL RESULT: FAIL");

        $finish;
    end

endmodule
