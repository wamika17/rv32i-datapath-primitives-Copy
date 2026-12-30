
`timescale 1ns/1ps

module tb_rv32i_core;

    reg clk;
    reg rst;

    wire [31:0] pc;
    reg  [31:0] instr;

    wire [31:0] mem_addr;
    wire mem_read;
    wire mem_write;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;
    reg  [31:0] mem_rdata;

    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:2047];

    integer i;
    integer passed;
    integer failed;

    rv32i_core dut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .instr(instr),
        .mem_addr(mem_addr),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata)
    );

    // Clock
    always #5 clk = ~clk;

    // External instruction memory
    always @(*) begin
        instr = imem[pc[9:2]];
    end

    // External data memory read
    always @(*) begin
        mem_rdata = dmem[mem_addr[12:2]];
    end

    // External data memory write
    always @(posedge clk) begin
        if (!rst && mem_write) begin
            for (i = 0; i < 4; i = i + 1) begin
                if (mem_wstrb[i])
                    dmem[mem_addr[12:2]][8*i +: 8]
                        <= mem_wdata[8*i +: 8];
            end
        end
    end

    task check_value;
        input [255:0] test_name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual === expected) begin
                $display("PASS: %0s | Actual = %h", test_name, actual);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Actual = %h Expected = %h",
                         test_name, actual, expected);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        passed = 0;
        failed = 0;

        for (i = 0; i < 256; i = i + 1)
            imem[i] = 32'h00000013; // NOP

        for (i = 0; i < 2048; i = i + 1)
            dmem[i] = 32'd0;

        // Five required instructions
        imem[0]  = 32'h00812283; // lw x5, 8(x2)
        imem[1]  = 32'hFE512E23; // sw x5, -4(x2)
        imem[2]  = 32'h00209863; // bne x1, x2, 16
        imem[6]  = 32'h000280E7; // jalr x1, 0(x5)
        imem[16] = 32'h10000197; // auipc x3, 0x10000

        // External data memory initialization
        dmem[1026] = 32'h00000040; // Address 0x1008

        // Apply reset
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Initialize registers through the register-file storage
        dut.u_regfile.regs[1] = 32'h00000001;
        dut.u_regfile.regs[2] = 32'h00001000;

        // -------------------------------------------------
        // Instruction 1: LW x5, 8(x2)
        // -------------------------------------------------
        @(posedge clk);
        #1;
        check_value("LW: PC advances to 0x04", pc, 32'h00000004);
        check_value("LW: x5 receives loaded data",
                    dut.u_regfile.regs[5], 32'h00000040);

        // -------------------------------------------------
        // Instruction 2: SW x5, -4(x2)
        // -------------------------------------------------
        @(posedge clk);
        #1;
        check_value("SW: PC advances to 0x08", pc, 32'h00000008);
        check_value("SW: memory[0x0FFC] receives x5",
                    dmem[1023], 32'h00000040);

        // -------------------------------------------------
        // Instruction 3: BNE x1, x2, 16
        // -------------------------------------------------
        @(posedge clk);
        #1;
        check_value("BNE: branch target is 0x18",
                    pc, 32'h00000018);

        // -------------------------------------------------
        // Instruction 4: JALR x1, 0(x5)
        // -------------------------------------------------
        @(posedge clk);
        #1;
        check_value("JALR: target is 0x40",
                    pc, 32'h00000040);
        check_value("JALR: link address written to x1",
                    dut.u_regfile.regs[1], 32'h0000001C);

        // -------------------------------------------------
        // Instruction 5: AUIPC x3, 0x10000
        // -------------------------------------------------
        @(posedge clk);
        #1;
        check_value("AUIPC: PC advances to 0x44",
                    pc, 32'h00000044);
        check_value("AUIPC: x3 = PC + 0x10000000",
                    dut.u_regfile.regs[3], 32'h10000040);

        $display("---------------------------------------");
        $display("RV32I CORE INTEGRATION TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("---------------------------------------");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

    initial begin
        $dumpfile("Assignment_3/simulations/rv32i_core.vcd");
        $dumpvars(0, tb_rv32i_core);
    end

endmodule
