
`timescale 1ns/1ps

module tb_mux2;

    reg [4:0] a5, b5;
    wire [4:0] y5;

    reg [31:0] a32, b32;
    wire [31:0] y32;

    reg sel;

    mux2 #(.WIDTH(5)) m1 (
        .a(a5), .b(b5), .sel(sel), .y(y5)
    );

    mux2 #(.WIDTH(32)) m2 (
        .a(a32), .b(b32), .sel(sel), .y(y32)
    );

    initial begin

        $dumpfile("Simulations/mux2.vcd");
        $dumpvars(0, tb_mux2);

        a5 = 5'b10101;
        b5 = 5'b01010;

        a32 = 32'hAAAAAAAA;
        b32 = 32'h55555555;

        sel = 0;
        #10;

        if (y5 !== a5 || y32 !== a32)
            $display("TEST 1 FAILED");
        else
            $display("TEST 1 PASSED: Select A");

        sel = 1;
        #10;

        if (y5 !== b5 || y32 !== b32)
            $display("TEST 2 FAILED");
        else
            $display("TEST 2 PASSED: Select B");

        $finish;

    end

    initial begin
        $monitor("Time=%0t sel=%b y5=%b y32=%h",
                  $time, sel, y5, y32);
    end

endmodule
