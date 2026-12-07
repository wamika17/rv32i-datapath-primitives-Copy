
`timescale 1ns/1ps

module tb_mux4;

    reg [4:0] a5, b5, c5, d5;
    wire [4:0] y5;

    reg [31:0] a32, b32, c32, d32;
    wire [31:0] y32;

    reg [1:0] sel;

    mux4 #(.WIDTH(5)) m1 (
        .a(a5), .b(b5), .c(c5), .d(d5),
        .sel(sel), .y(y5)
    );

    mux4 #(.WIDTH(32)) m2 (
        .a(a32), .b(b32), .c(c32), .d(d32),
        .sel(sel), .y(y32)
    );

    initial begin

        $dumpfile("Simulations/mux4.vcd");
        $dumpvars(0, tb_mux4);

        a5 = 5'b00001;
        b5 = 5'b00010;
        c5 = 5'b00100;
        d5 = 5'b01000;

        a32 = 32'h11111111;
        b32 = 32'h22222222;
        c32 = 32'h33333333;
        d32 = 32'h44444444;

        sel = 2'b00;
        #10;
        if (y5 !== a5 || y32 !== a32)
            $display("TEST 1 FAILED");
        else
            $display("TEST 1 PASSED: Select A");

        sel = 2'b01;
        #10;
        if (y5 !== b5 || y32 !== b32)
            $display("TEST 2 FAILED");
        else
            $display("TEST 2 PASSED: Select B");

        sel = 2'b10;
        #10;
        if (y5 !== c5 || y32 !== c32)
            $display("TEST 3 FAILED");
        else
            $display("TEST 3 PASSED: Select C");

        sel = 2'b11;
        #10;
        if (y5 !== d5 || y32 !== d32)
            $display("TEST 4 FAILED");
        else
            $display("TEST 4 PASSED: Select D");

        $finish;

    end

    initial begin
        $monitor("Time=%0t sel=%b y5=%b y32=%h",
                  $time, sel, y5, y32);
    end

endmodule
