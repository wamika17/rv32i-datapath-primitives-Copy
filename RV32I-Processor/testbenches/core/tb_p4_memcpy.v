
`timescale 1ns/1ps

module tb_p4_memcpy;

    reg clk = 0;
    reg rst = 1;

    wire [31:0] pc, mem_addr, mem_wdata, mem_rdata;
    wire mem_read, mem_write;
    wire [3:0] mem_wstrb;

    integer i;
    integer pass_count = 0;
    integer fail_count = 0;

    reg [7:0] expected [0:12];

    rv32i_top #(
        .INIT_FILE("Assignment_3/programs/P4_memcpy.hex")
    ) dut (
        .clk(clk), .rst(rst), .pc(pc),
        .mem_addr(mem_addr), .mem_read(mem_read),
        .mem_write(mem_write), .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata)
    );

    always #5 clk = ~clk;

    initial begin
        expected[0]  = 8'h11;
        expected[1]  = 8'h22;
        expected[2]  = 8'h33;
        expected[3]  = 8'h44;
        expected[4]  = 8'h55;
        expected[5]  = 8'h66;
        expected[6]  = 8'h77;
        expected[7]  = 8'h88;
        expected[8]  = 8'h99;
        expected[9]  = 8'hAA;
        expected[10] = 8'hBB;
        expected[11] = 8'hCC;
        expected[12] = 8'hDD;

        // Clear data memory
        for (i = 0; i < 1024; i = i + 1)
            dut.u_dmem.mem[i] = 0;

        // Initialise source data
        dut.u_dmem.mem[0] = 32'h44332211;
        dut.u_dmem.mem[1] = 32'h88776655;
        dut.u_dmem.mem[2] = 32'hCCBBAA99;
        dut.u_dmem.mem[3] = 32'h000000DD;

        $dumpfile("Assignment_3/simulations/P4_memcpy.vcd");
        $dumpvars(0, tb_p4_memcpy);

        // Debug monitor: instruction, opcode and memory signals
        $monitor(
            "T=%0t PC=%h INSTR=%h OPCODE=%b READ=%b WRITE=%b ADDR=%h RDATA=%h x5=%h x8=%h",
            $time,
            pc,
            dut.u_core.instr,
            dut.u_core.instr[6:0],
            mem_read,
            mem_write,
            mem_addr,
            mem_rdata,
            dut.u_core.u_regfile.regs[5],
            dut.u_core.u_regfile.regs[8]
        );

        #12 rst = 0;

        repeat (100) @(posedge clk);
        #1;

        // Check all 13 copied bytes
        for (i = 0; i < 13; i = i + 1) begin
            if (dut.u_dmem.mem[64 + i/4][(i%4)*8 +: 8] === expected[i]) begin
                $display("PASS: Byte %0d copied correctly", i);
                pass_count = pass_count + 1;
            end else begin
                $display(
                    "FAIL: Byte %0d expected %h got %h",
                    i,
                    expected[i],
                    dut.u_dmem.mem[64 + i/4][(i%4)*8 +: 8]
                );
                fail_count = fail_count + 1;
            end
        end

        // Check copied byte count
        if (dut.u_core.u_regfile.regs[10] == 13) begin
            $display("PASS: x10 contains count 13");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: x10 = %0d", dut.u_core.u_regfile.regs[10]);
            fail_count = fail_count + 1;
        end

        // Check program completion
        if (pc == 40) begin
            $display("PASS: Program reached done loop");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: PC = %h", pc);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("PASS = %0d | FAIL = %0d", pass_count, fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule
