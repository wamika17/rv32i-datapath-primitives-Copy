
`timescale 1ns/1ps
`include "rv32i_defines.vh"

module tb_imm_gen;

    reg [31:0] instr;
    reg [2:0] imm_src;
    wire [31:0] imm;

    imm_gen uut (
        .instr(instr),
        .imm_src(imm_src),
        .imm(imm)
    );

    initial begin

        $dumpfile("Simulations/imm_gen.vcd");
        $dumpvars(0, tb_imm_gen);

        // Test 1: I-type, immediate = -1
        instr = 32'hFFF00093;
        imm_src = `IMM_I;
        #10;
        if (imm === 32'hFFFFFFFF)
            $display("TEST 1 PASSED: I-type");
        else
            $display("TEST 1 FAILED: I-type, got %h", imm);

        // Test 2: S-type, immediate = -1
        instr = 32'hFE000FA3;
        imm_src = `IMM_S;
        #10;
        if (imm === 32'hFFFFFFFF)
            $display("TEST 2 PASSED: S-type");
        else
            $display("TEST 2 FAILED: S-type, got %h", imm);

        // Test 3: B-type, immediate = -16
        instr = 32'hFEF008E3;
        imm_src = `IMM_B;
        #10;
        if (imm === 32'hFFFFFFF0)
            $display("TEST 3 PASSED: B-type");
        else
            $display("TEST 3 FAILED: B-type, got %h", imm);

        // Test 4: U-type
        instr = 32'hABCDE0B7;
        imm_src = `IMM_U;
        #10;
        if (imm === 32'hABCDE000)
            $display("TEST 4 PASSED: U-type");
        else
            $display("TEST 4 FAILED: U-type, got %h", imm);

        // Test 5: J-type, immediate = -2
        instr = 32'hFFFFFFFF;
        imm_src = `IMM_J;
        #10;
        if (imm === 32'hFFFFFFFE)
            $display("TEST 5 PASSED: J-type");
        else
            $display("TEST 5 FAILED: J-type, got %h", imm);

        $finish;

    end

    initial begin
        $monitor("Time=%0t Format=%b Instruction=%h Immediate=%h",
                 $time, imm_src, instr, imm);
    end

endmodule
