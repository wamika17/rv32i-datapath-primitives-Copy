
`timescale 1ns/1ps

module tb_branch_unit;

    reg branch;
    reg [2:0] funct3;
    reg [31:0] rs1, rs2;
    wire branch_taken;

    integer passed = 0;
    integer failed = 0;

    branch_unit uut (
        .branch(branch),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .branch_taken(branch_taken)
    );

    task check;
        input b;
        input [2:0] f;
        input [31:0] a, c;
        input expected;
        input [200:0] test_name;
        begin
            branch = b;
            funct3 = f;
            rs1 = a;
            rs2 = c;
            #10;

            if (branch_taken === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%b Got=%b",
                         test_name, expected, branch_taken);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("Assignment_2/simulations/branch_unit.vcd");
        $dumpvars(0, tb_branch_unit);

        // Equality branches
        check(1, 3'b000, 32'd10, 32'd10, 1, "BEQ taken");
        check(1, 3'b000, 32'd10, 32'd20, 0, "BEQ not taken");
        check(1, 3'b001, 32'd10, 32'd20, 1, "BNE taken");
        check(1, 3'b001, 32'd10, 32'd10, 0, "BNE not taken");

        // Signed comparisons
        check(1, 3'b100, 32'hFFFFFFFF, 32'd1, 1, "BLT: -1 < 1");
        check(1, 3'b101, 32'd1, 32'hFFFFFFFF, 1, "BGE: 1 >= -1");

        // Unsigned comparisons
        check(1, 3'b110, 32'hFFFFFFFF, 32'd1, 0, "BLTU: unsigned max < 1");
        check(1, 3'b111, 32'hFFFFFFFF, 32'd1, 1, "BGEU: unsigned max >= 1");

        // Reverse signed/unsigned cases
        check(1, 3'b100, 32'd1, 32'hFFFFFFFF, 0, "BLT: 1 < -1");
        check(1, 3'b110, 32'd1, 32'hFFFFFFFF, 1, "BLTU: 1 < unsigned max");

        // Equality boundary cases
        check(1, 3'b100, 32'd5, 32'd5, 0, "BLT equality boundary");
        check(1, 3'b101, 32'd5, 32'd5, 1, "BGE equality boundary");
        check(1, 3'b110, 32'd5, 32'd5, 0, "BLTU equality boundary");
        check(1, 3'b111, 32'd5, 32'd5, 1, "BGEU equality boundary");

        // Disabled branch
        check(0, 3'b000, 32'd10, 32'd10, 0, "Branch disabled");

        // Unsupported funct3 values
        check(1, 3'b010, 32'd10, 32'd20, 0, "Invalid funct3 010");
        check(1, 3'b011, 32'd10, 32'd20, 0, "Invalid funct3 011");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q3 BRANCH UNIT TEST: ALL TESTS PASSED");
        else
            $display("Q3 BRANCH UNIT TEST: FAILED");

        $finish;
    end

endmodule
