
`timescale 1ns/1ps

module tb_next_pc;

    reg [31:0] pc, rs1_data, imm;
    reg jalr, jump, branch_taken;

    wire [31:0] pc_plus4, pc_next;

    integer passed = 0;
    integer failed = 0;

    next_pc uut (
        .pc(pc),
        .rs1_data(rs1_data),
        .imm(imm),
        .jalr(jalr),
        .jump(jump),
        .branch_taken(branch_taken),
        .pc_plus4(pc_plus4),
        .pc_next(pc_next)
    );

    task check;
        input [31:0] expected_pc4;
        input [31:0] expected_next;
        input [200:0] test_name;
        begin
            #10;
            if (pc_plus4 === expected_pc4 &&
                pc_next === expected_next) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("  PC+4 expected=%h got=%h",
                         expected_pc4, pc_plus4);
                $display("  PC_NEXT expected=%h got=%h",
                         expected_next, pc_next);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("Assignment_2/simulations/next_pc.vcd");
        $dumpvars(0, tb_next_pc);

        pc = 32'h00001000;
        rs1_data = 32'h00002000;
        imm = 32'h00000020;
        jalr = 0;
        jump = 0;
        branch_taken = 0;
        check(32'h00001004, 32'h00001004, "Sequential PC");

        branch_taken = 1;
        check(32'h00001004, 32'h00001020, "Branch taken");

        jump = 1;
        branch_taken = 0;
        check(32'h00001004, 32'h00001020, "JAL jump");

        branch_taken = 1;
        check(32'h00001004, 32'h00001020,
              "JAL priority over branch");

        jalr = 1;
        jump = 0;
        branch_taken = 0;
        check(32'h00001004, 32'h00002020, "JALR target");

        // JALR must clear bit zero
        rs1_data = 32'h00002001;
        imm = 32'h00000002;
        check(32'h00001004, 32'h00002002,
              "JALR clears bit zero");

        // JALR has priority over jump and branch
        jump = 1;
        branch_taken = 1;
        check(32'h00001004, 32'h00002003 & 32'hFFFFFFFE,
              "JALR highest priority");

        // Negative offset
        jalr = 0;
        jump = 1;
        pc = 32'h00001000;
        imm = 32'hFFFFFFF0;
        check(32'h00001004, 32'h00000FF0,
              "JAL negative offset");

        // PC+4 must always be exported
        jalr = 1;
        jump = 0;
        branch_taken = 0;
        rs1_data = 32'h00003000;
        imm = 32'h00000010;
        check(32'h00001004, 32'h00003010,
              "PC+4 remains available during JALR");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q5 NEXT-PC TEST: ALL TESTS PASSED");
        else
            $display("Q5 NEXT-PC TEST: FAILED");

        $finish;
    end

endmodule
