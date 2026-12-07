
`timescale 1ns/1ps

module tb_regfile;

    reg clk;
    reg rst;
    reg reg_write;

    reg [4:0] rs1_addr;
    reg [4:0] rs2_addr;
    reg [4:0] rd_addr;

    reg [31:0] rd_data;

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    regfile uut (
        .clk(clk),
        .rst(rst),
        .reg_write(reg_write),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("Simulations/regfile.vcd");
        $dumpvars(0, tb_regfile);

        clk = 0;
        rst = 0;
        reg_write = 0;

        rs1_addr = 0;
        rs2_addr = 0;
        rd_addr = 0;
        rd_data = 0;

        // Test 1: Reset all registers
        #2 rst = 1;
        #10 rst = 0;
        #1;

        if (rs1_data === 32'd0 && rs2_data === 32'd0)
            $display("TEST 1 PASSED: Reset and x0 reads");
        else
            $display("TEST 1 FAILED: Reset");

        // Test 2: Write value into x5
        @(negedge clk);
        reg_write = 1;
        rd_addr = 5;
        rd_data = 32'h12345678;

        @(posedge clk);
        #1;
        reg_write = 0;

        rs1_addr = 5;
        #1;

        if (rs1_data === 32'h12345678)
            $display("TEST 2 PASSED: Write and read x5");
        else
            $display("TEST 2 FAILED: x5 = %h", rs1_data);

        // Test 3: Write x6 and read two registers
        @(negedge clk);
        reg_write = 1;
        rd_addr = 6;
        rd_data = 32'hABCDEF12;

        @(posedge clk);
        #1;
        reg_write = 0;

        rs1_addr = 5;
        rs2_addr = 6;
        #1;

        if (rs1_data === 32'h12345678 &&
            rs2_data === 32'hABCDEF12)
            $display("TEST 3 PASSED: Two independent read ports");
        else
            $display("TEST 3 FAILED: rs1=%h rs2=%h",
                     rs1_data, rs2_data);

        // Test 4: Attempt to write into x0
        @(negedge clk);
        reg_write = 1;
        rd_addr = 0;
        rd_data = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        reg_write = 0;
        rs1_addr = 0;
        rs2_addr = 0;
        #1;

        if (rs1_data === 32'd0 && rs2_data === 32'd0)
            $display("TEST 4 PASSED: x0 cannot be modified");
        else
            $display("TEST 4 FAILED: x0");

        // Test 5: Read x5 before and after a write
        @(negedge clk);
        rs1_addr = 5;
        rd_addr = 5;
        rd_data = 32'hDEADBEEF;
        reg_write = 1;

        #1;
        if (rs1_data === 32'h12345678)
            $display("TEST 5 PASSED: Old value before clock edge");
        else
            $display("TEST 5 FAILED: Old value = %h", rs1_data);

        @(posedge clk);
        #1;

        if (rs1_data === 32'hDEADBEEF)
            $display("TEST 6 PASSED: New value after clock edge");
        else
            $display("TEST 6 FAILED: New value = %h", rs1_data);

        reg_write = 0;

        #10;
            // Test 7: Reset clears previously written registers
    @(negedge clk);
    rst = 1;

    @(posedge clk);
    #1;

    rst = 0;
    rs1_addr = 5;
    rs2_addr = 6;
    #1;

    if (rs1_data === 32'd0 && rs2_data === 32'd0)
        $display("TEST 7 PASSED: Reset clears all registers");
    else
        $display("TEST 7 FAILED: Reset clearing");
        $finish;

    end

    initial begin
        $monitor("Time=%0t clk=%b rst=%b WE=%b RD=%d WD=%h RS1=%d R1=%h RS2=%d R2=%h",
                 $time, clk, rst, reg_write, rd_addr, rd_data,
                 rs1_addr, rs1_data, rs2_addr, rs2_data);
    end

endmodule
