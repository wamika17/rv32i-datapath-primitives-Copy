
`timescale 1ns/1ps

module tb_lsu;

    reg mem_write;
    reg [2:0] funct3;
    reg [1:0] addr_lsb;
    reg [31:0] store_data, mem_rdata;

    wire [31:0] mem_wdata;
    wire [3:0] wstrb;
    wire [31:0] load_data;

    integer passed = 0;
    integer failed = 0;

    lsu uut (
        .mem_write(mem_write),
        .funct3(funct3),
        .addr_lsb(addr_lsb),
        .store_data(store_data),
        .mem_rdata(mem_rdata),
        .mem_wdata(mem_wdata),
        .wstrb(wstrb),
        .load_data(load_data)
    );

    task check;
        input [31:0] expected_wdata;
        input [3:0] expected_wstrb;
        input [31:0] expected_load;
        input [200:0] test_name;
        begin
            #10;
            if (mem_wdata === expected_wdata &&
                wstrb === expected_wstrb &&
                load_data === expected_load) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("  WDATA expected=%h got=%h", expected_wdata, mem_wdata);
                $display("  WSTRB expected=%b got=%b", expected_wstrb, wstrb);
                $display("  LOAD expected=%h got=%h", expected_load, load_data);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("Assignment_2/simulations/lsu.vcd");
        $dumpvars(0, tb_lsu);

        mem_write = 0;
        store_data = 32'h000000EE;
        mem_rdata = 32'hAABBCCDD;

        // Store tests
        mem_write = 1;
        funct3 = 3'b000;
        addr_lsb = 2'b01;
        #1;
        check(32'h0000EE00, 4'b0010, 32'hFFFFFFCC, "SB lane 1");
        funct3 = 3'b001;
        addr_lsb = 2'b10;
        store_data = 32'h00001234;
        #1;
        check(32'h12340000, 4'b1100, 32'hFFFFAABB, "SH upper half");

        funct3 = 3'b010;
        addr_lsb = 2'b00;
        store_data = 32'h12345678;
        #1;
        check(32'h12345678, 4'b1111, 32'hAABBCCDD, "SW full word");

        // Load tests
        mem_write = 0;
        addr_lsb = 2'b00;
        funct3 = 3'b000;
        #1;
        check(0, 0, 32'hFFFFFFDD, "LB sign extension");

        funct3 = 3'b100;
        #1;
        check(0, 0, 32'h000000DD, "LBU zero extension");

        funct3 = 3'b001;
        addr_lsb = 2'b10;
        #1;
        check(0, 0, 32'hFFFFAABB, "LH upper half");

        funct3 = 3'b101;
        #1;
        check(0, 0, 32'h0000AABB, "LHU upper half");

        funct3 = 3'b010;
        addr_lsb = 2'b00;
        #1;
        check(0, 0, 32'hAABBCCDD, "LW full word");

        // wstrb must be zero when mem_write is low
        funct3 = 3'b000;
        addr_lsb = 2'b11;
        store_data = 32'hFFFFFFFF;
        #1;
        check(0, 0, 32'hFFFFFFAA, "Write disabled");

        // Misaligned access checks
        mem_write = 1;
        funct3 = 3'b001;
        addr_lsb = 2'b01;
        #1;
        check(0, 0, 32'h00000000, "Misaligned SH");

        funct3 = 3'b010;
        addr_lsb = 2'b01;
        #1;
        check(0, 0, 32'h00000000, "Misaligned SW");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);

        if (failed == 0)
            $display("Q4 LSU TEST: ALL TESTS PASSED");
        else
            $display("Q4 LSU TEST: FAILED");

        $finish;
    end

endmodule
