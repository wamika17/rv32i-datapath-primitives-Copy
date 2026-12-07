
`timescale 1ns/1ps

module tb_imem;

    reg [31:0] addr;

    wire [31:0] instr;
    wire [31:0] wrong_instr;

    integer errors;

    imem #(
        .DEPTH(256),
        .INIT_FILE("program.hex")
    ) uut (
        .addr(addr),
        .instr(instr)
    );

    // Demonstration of incorrect byte-address indexing
    imem_bad #(
        .DEPTH(256),
        .INIT_FILE("program.hex")
    ) bad (
        .addr(addr),
        .instr(wrong_instr)
    );

    initial begin

        $dumpfile("Simulations/imem.vcd");
        $dumpvars(0, tb_imem);

        errors = 0;

        // Fetch instruction 1
        addr = 32'h00000000;
        #10;
        $display("ADDR=%h INSTR=%h", addr, instr);

        if (instr !== 32'h00500093)
            errors = errors + 1;

        // Fetch instruction 2
        addr = 32'h00000004;
        #10;
        $display("ADDR=%h CORRECT=%h WRONG=%h",
                 addr, instr, wrong_instr);

        if (instr !== 32'h00C00113)
            errors = errors + 1;

        // Fetch instruction 3
        addr = 32'h00000008;
        #10;
        $display("ADDR=%h CORRECT=%h WRONG=%h",
                 addr, instr, wrong_instr);

        if (instr !== 32'h002081B3)
            errors = errors + 1;

        // Fetch instruction 4
        addr = 32'h0000000C;
        #10;
        $display("ADDR=%h INSTR=%h", addr, instr);

        if (instr !== 32'h40110233)
            errors = errors + 1;

        // Fetch instruction 5
        addr = 32'h00000010;
        #10;
        $display("ADDR=%h INSTR=%h", addr, instr);

        if (instr !== 32'h0041A2B3)
            errors = errors + 1;

        // Fetch instruction 6
        addr = 32'h00000014;
        #10;
        $display("ADDR=%h INSTR=%h", addr, instr);

        if (instr !== 32'hFE0008E3)
            errors = errors + 1;

        // Misaligned address demonstration
        addr = 32'h00000002;
        #10;
        $display("MISALIGNED ADDR=%h INSTR=%h", addr, instr);

        $display("-----------------------------");
        $display("ERRORS = %0d", errors);
        $display("-----------------------------");

        $finish;

    end

endmodule


// Incorrect implementation for comparison only
module imem_bad #(
    parameter DEPTH = 256,
    parameter INIT_FILE = "program.hex"
)(
    input wire [31:0] addr,
    output wire [31:0] instr
);

    reg [31:0] mem [0:DEPTH-1];

    initial begin
        $readmemh(INIT_FILE, mem);
    end

    // Incorrect: uses byte address as word index
    assign instr = mem[addr];

endmodule
