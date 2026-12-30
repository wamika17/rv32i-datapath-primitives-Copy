
`timescale 1ns/1ps

module tb_arith_core;

    reg clk;
    reg rst;

    integer passed = 0;
    integer failed = 0;
    integer i;

    arith_core uut (
        .clk(clk),
        .rst(rst)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task check_register;
        input integer reg_num;
        input [31:0] expected;
        begin
            if (uut.regfile.regs[reg_num] === expected) begin
                $display("PASS: x%0d = %h",
                         reg_num, uut.regfile.regs[reg_num]);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: x%0d | Expected=%h Got=%h",
                         reg_num, expected,
                         uut.regfile.regs[reg_num]);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("Assignment_2/simulations/arith_core.vcd");
        $dumpvars(0, tb_arith_core);

        rst = 1;

        // Allow reset to take effect
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Execute all 14 instructions
        repeat (14) @(posedge clk);
        #1;

        $display("");
        $display("======= REGISTER VERIFICATION =======");

        for (i = 0; i < 14; i = i + 1) begin
            case (i)
                0:  check_register(i, 32'h00000000);
                1:  check_register(i, 32'h0000000F);
                2:  check_register(i, 32'hFFFFFFFD);
                3:  check_register(i, 32'h0000000C);
                4:  check_register(i, 32'h00000012);
                5:  check_register(i, 32'h0000000D);
                6:  check_register(i, 32'hFFFFFFFF);
                7:  check_register(i, 32'hFFFFFFF2);
                8:  check_register(i, 32'h00000001);
                9:  check_register(i, 32'h00000000);
                10: check_register(i, 32'h000000F0);
                11: check_register(i, 32'h00000000);
                12: check_register(i, 32'hFFFFFFFF);
                13: check_register(i, 32'h00000007);
            endcase
        end

        $display("-------------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q6 ARITH CORE TEST: ALL TESTS PASSED");
        else
            $display("Q6 ARITH CORE TEST: FAILED");

        $finish;
    end

endmodule
