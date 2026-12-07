
`timescale 1ns/1ps

module tb_dmem;

    reg clk;
    reg mem_write;
    reg [31:0] addr;
    reg [31:0] wdata;
    reg [3:0] wstrb;

    wire [31:0] rdata;

    dmem uut (
        .clk(clk),
        .mem_write(mem_write),
        .addr(addr),
        .wdata(wdata),
        .wstrb(wstrb),
        .rdata(rdata)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        $dumpfile("Simulations/dmem.vcd");
        $dumpvars(0, tb_dmem);

        clk = 0;
        mem_write = 0;
        addr = 32'h00000004;
        wdata = 0;
        wstrb = 0;

        // Test 1: Read initially zero memory
        #10;
        $display("Initial Read = %h", rdata);

        // Test 2: Write complete 32-bit word
        @(negedge clk);
        mem_write = 1;
        wdata = 32'hAABBCCDD;
        wstrb = 4'b1111;

        @(posedge clk);
        #1;
        $display("Full Word Write = %h", rdata);

        // Test 3: Update byte lanes 0 and 2
        @(negedge clk);
        wdata = 32'h11223344;
        wstrb = 4'b0101;

        @(posedge clk);
        #1;
        $display("Partial Write 1 = %h", rdata);

        // Test 4: Update byte lane 1 only
        @(negedge clk);
        wdata = 32'h55667788;
        wstrb = 4'b0010;

        @(posedge clk);
        #1;
        $display("Partial Write 2 = %h", rdata);

        // Test 5: Update byte lane 3 only
        @(negedge clk);
        wdata = 32'h99AABBCC;
        wstrb = 4'b1000;

        @(posedge clk);
        #1;
        $display("Partial Write 3 = %h", rdata);

        // Test 6: Disable writing
        @(negedge clk);
        mem_write = 0;
        wdata = 32'hFFFFFFFF;
        wstrb = 4'b1111;

        @(posedge clk);
        #1;
        $display("Write Disabled = %h", rdata);

        #10;
        $finish;

    end

    initial begin
        $monitor("Time=%0t CLK=%b WE=%b ADDR=%h WDATA=%h WSTRB=%b RDATA=%h",
                 $time, clk, mem_write, addr, wdata, wstrb, rdata);
    end

endmodule
