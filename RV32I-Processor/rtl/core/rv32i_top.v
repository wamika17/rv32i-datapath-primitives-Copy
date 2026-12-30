
module rv32i_top #(
    parameter INIT_FILE = "program.hex"
)(
    input  wire        clk,
    input  wire        rst,

    output wire [31:0] pc,

    // Data memory interface (also useful for observation)
    output wire [31:0] mem_addr,
    output wire        mem_read,
    output wire        mem_write,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,
    output wire [31:0] mem_rdata
);

    wire [31:0] instr;

    // 1. Processor core
    rv32i_core u_core (
        .clk       (clk),
        .rst       (rst),
        .pc        (pc),
        .instr     (instr),
        .mem_addr  (mem_addr),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .mem_wdata (mem_wdata),
        .mem_wstrb (mem_wstrb),
        .mem_rdata (mem_rdata)
    );

    // 2. Instruction memory
    imem #(
        .DEPTH(1024),
        .INIT_FILE(INIT_FILE)
    ) u_imem (
        .addr  (pc),
        .instr (instr)
    );

    // 3. Data memory
    dmem #(
        .DEPTH(1024)
    ) u_dmem (
        .clk       (clk),
        .addr      (mem_addr),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .wdata     (mem_wdata),
        .wstrb     (mem_wstrb),
        .rdata     (mem_rdata)
    );

endmodule
