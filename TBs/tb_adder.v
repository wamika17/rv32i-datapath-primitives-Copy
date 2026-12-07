
`timescale 1ns/1ps

module tb_adder;

    reg  [31:0] a, b;
    wire [31:0] sum;

    adder uut (
        .a(a),
        .b(b),
        .sum(sum)
    );

    initial begin

        $dumpfile("Simulations/adder.vcd");
        $dumpvars(0, tb_adder);

        a = 32'h00000000;
        b = 32'h00000000;
        #10;

        a = 32'h00000005;
        b = 32'h00000003;
        #10;

        a = 32'hFFFFFFFF;
        b = 32'h00000001;
        #10;

        a = 32'h00000040;
        b = 32'hFFFFFFE0;
        #10;

        $finish;

    end

    initial begin
        $monitor("Time=%0t A=%h B=%h SUM=%h",
                 $time, a, b, sum);
    end

endmodule
