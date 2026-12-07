
`timescale 1ns/1ps
`include "rv32i_defines.vh"

module tb_alu;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    wire [31:0] alu_result;

    integer pass_count;
    integer fail_count;

    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .alu_result(alu_result)
    );

    // Expected result calculation
    function [31:0] reference_result;
        input [3:0] op;
        input [31:0] x, y;

        begin
            case (op)

                `ALU_ADD: reference_result = x + y;
                `ALU_SUB: reference_result = x - y;
                `ALU_AND: reference_result = x & y;
                `ALU_OR: reference_result = x | y;
                `ALU_XOR: reference_result = x ^ y;
                `ALU_SLL: reference_result = x << y[4:0];
                `ALU_SRL: reference_result = x >> y[4:0];
                `ALU_SRA: reference_result = $signed(x) >>> y[4:0];
                `ALU_SLT: reference_result =
                    ($signed(x) < $signed(y)) ? 32'd1 : 32'd0;
                `ALU_SLTU: reference_result =
                    (x < y) ? 32'd1 : 32'd0;
                `ALU_PASS_B: reference_result = y;

                default: reference_result = 32'd0;

            endcase
        end
    endfunction

    // Test every operation for each input pair
    task test_vector;
        input [31:0] va;
        input [31:0] vb;

        integer k;
        reg [31:0] expected;

        begin
            a = va;
            b = vb;

            for (k = 0; k < 11; k = k + 1) begin

                alu_ctrl = k;
                #5;

                expected = reference_result(alu_ctrl, a, b);

                if (alu_result === expected) begin
                    pass_count = pass_count + 1;
                    $display("PASS: CTRL=%b A=%h B=%h RESULT=%h",
                             alu_ctrl, a, b, alu_result);
                end
                else begin
                    fail_count = fail_count + 1;
                    $display("FAIL: CTRL=%b A=%h B=%h EXPECTED=%h ACTUAL=%h",
                             alu_ctrl, a, b, expected, alu_result);
                end

            end
        end
    endtask

    initial begin

        $dumpfile("Simulations/alu.vcd");
        $dumpvars(0, tb_alu);

        pass_count = 0;
        fail_count = 0;

        // Test 1: Zero operands
        test_vector(32'h00000000, 32'h00000000);

        // Test 2: Negative boundary and shift amount 33
        test_vector(32'h80000000, 32'd33);

        // Test 3: Maximum positive signed value
        test_vector(32'h7FFFFFFF, 32'hFFFFFFFF);

        // Test 4: All ones and one
        test_vector(32'hFFFFFFFF, 32'h00000001);

        // Test 5: Specific shift test from assignment
        test_vector(32'h00000001, 32'd33);

        // Test invalid control value
        a = 32'hFFFFFFFF;
        b = 32'h12345678;
        alu_ctrl = 4'b1111;
        #5;

        if (alu_result === 32'd0) begin
            pass_count = pass_count + 1;
            $display("PASS: Invalid control produces zero");
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: Invalid control");
        end

        $display("--------------------------------");
        $display("TOTAL PASSED = %0d", pass_count);
        $display("TOTAL FAILED = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
