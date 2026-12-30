
`timescale 1ns/1ps

module tb_control_unit;

    reg [31:0] instr;

    wire reg_write;
    wire [2:0] imm_src;
    wire alu_src_a, alu_src_b;
    wire mem_write, mem_read;
    wire [1:0] result_src;
    wire branch, jump, jalr;
    wire [1:0] alu_op;

    integer passed, failed;

    control_unit dut (
        .instr(instr),
        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .alu_op(alu_op)
    );

    task check;
        input [31:0] test_instr;
        input [14:0] expected;
        input [8*40-1:0] test_name;
        reg [14:0] actual;
        begin
            instr = test_instr;
            #10;

            actual = {
                reg_write, imm_src, alu_src_a, alu_src_b,
                mem_write, mem_read, result_src,
                branch, jump, jalr, alu_op
            };

            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %b", expected);
                $display("Actual   = %b", actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("Assignment_2/simulations/control_unit.vcd");
        $dumpvars(0, tb_control_unit);

        passed = 0;
        failed = 0;
        instr = 0;

        check({25'b0,7'b0110011}, 15'b1_000_0_0_0_0_00_0_0_0_10, "R-type");
        check({25'b0,7'b0010011}, 15'b1_000_0_1_0_0_00_0_0_0_10, "I-type ALU");
        check({25'b0,7'b0000011}, 15'b1_000_0_1_0_1_01_0_0_0_00, "Load");
        check({25'b0,7'b0100011}, 15'b0_001_0_1_1_0_00_0_0_0_00, "Store");
        check({25'b0,7'b1100011}, 15'b0_010_0_0_0_0_00_1_0_0_00, "Branch");
        check({25'b0,7'b1101111}, 15'b1_100_0_1_0_0_10_0_1_0_00, "JAL");
        check({25'b0,7'b1100111}, 15'b1_000_0_1_0_0_10_0_1_1_00, "JALR");
        check({25'b0,7'b0110111}, 15'b1_011_0_1_0_0_00_0_0_0_01, "LUI");
        check({25'b0,7'b0010111}, 15'b1_011_1_1_0_0_00_0_0_0_00, "AUIPC");
        check({25'b0,7'b0001111}, 15'b0_000_0_0_0_0_00_0_0_0_00, "FENCE");
        check({25'b0,7'b1110011}, 15'b0_000_0_0_0_0_00_0_0_0_00, "SYSTEM");
        check({25'b0,7'b1111111}, 15'b0_000_0_0_0_0_00_0_0_0_00, "Unknown opcode");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q1 DECODER TEST: ALL TESTS PASSED");
        else
            $display("Q1 DECODER TEST: FAILED");

        $finish;
    end

endmodule
