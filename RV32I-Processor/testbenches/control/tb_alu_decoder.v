
`timescale 1ns/1ps

module tb_alu_decoder;

    reg [1:0] alu_op;
    reg [2:0] funct3;
    reg funct7_5;
    reg opcode_5;

    wire [3:0] alu_ctrl;

    integer passed, failed;

    alu_decoder dut (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .opcode_5(opcode_5),
        .alu_ctrl(alu_ctrl)
    );

    task check;
        input [1:0] op;
        input [2:0] f3;
        input f7;
        input op5;
        input [3:0] expected;
        input [8*40-1:0] test_name;

        begin
            alu_op = op;
            funct3 = f3;
            funct7_5 = f7;
            opcode_5 = op5;

            #10;

            if (alu_ctrl === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %b", expected);
                $display("Actual   = %b", alu_ctrl);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("Assignment_2/simulations/alu_decoder.vcd");
        $dumpvars(0, tb_alu_decoder);

        passed = 0;
        failed = 0;

        // ALUOP_ADD: ignores function fields
        check(2'b00, 3'b000, 1'b1, 1'b1, 4'b0000, "ALUOP_ADD");

        // ALUOP_PASSB: ignores function fields
        check(2'b01, 3'b111, 1'b1, 1'b1, 4'b1010, "ALUOP_PASSB");

        // R-type operations
        check(2'b10, 3'b000, 1'b0, 1'b1, 4'b0000, "R-type ADD");
        check(2'b10, 3'b000, 1'b1, 1'b1, 4'b0001, "R-type SUB");
        check(2'b10, 3'b001, 1'b0, 1'b1, 4'b0101, "R-type SLL");
        check(2'b10, 3'b010, 1'b0, 1'b1, 4'b1000, "R-type SLT");
        check(2'b10, 3'b011, 1'b0, 1'b1, 4'b1001, "R-type SLTU");
        check(2'b10, 3'b100, 1'b0, 1'b1, 4'b0100, "R-type XOR");
        check(2'b10, 3'b101, 1'b0, 1'b1, 4'b0110, "R-type SRL");
        check(2'b10, 3'b101, 1'b1, 1'b1, 4'b0111, "R-type SRA");
        check(2'b10, 3'b110, 1'b0, 1'b1, 4'b0011, "R-type OR");
        check(2'b10, 3'b111, 1'b0, 1'b1, 4'b0010, "R-type AND");

        // I-type operations
        check(2'b10, 3'b000, 1'b0, 1'b0, 4'b0000, "I-type ADD");
        check(2'b10, 3'b000, 1'b1, 1'b0, 4'b0000, "I-type ADDI with bit30=1");
        check(2'b10, 3'b001, 1'b0, 1'b0, 4'b0101, "I-type SLL");
        check(2'b10, 3'b010, 1'b0, 1'b0, 4'b1000, "I-type SLT");
        check(2'b10, 3'b011, 1'b0, 1'b0, 4'b1001, "I-type SLTU");
        check(2'b10, 3'b100, 1'b0, 1'b0, 4'b0100, "I-type XOR");
        check(2'b10, 3'b101, 1'b0, 1'b0, 4'b0110, "I-type SRLI");
        check(2'b10, 3'b101, 1'b1, 1'b0, 4'b0111, "I-type SRAI");
        check(2'b10, 3'b110, 1'b0, 1'b0, 4'b0011, "I-type OR");
        check(2'b10, 3'b111, 1'b0, 1'b0, 4'b0010, "I-type AND");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q2 ALU DECODER TEST: ALL TESTS PASSED");
        else
            $display("Q2 ALU DECODER TEST: FAILED");

        $finish;
    end

endmodule
