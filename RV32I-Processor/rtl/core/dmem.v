
module dmem #(
    parameter DEPTH = 1024
)(
    input  wire        clk,
    input  wire [31:0] addr,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] wdata,
    input  wire [3:0]  wstrb,
    output wire [31:0] rdata
);

    reg [31:0] mem [0:DEPTH-1];

    // Byte address to word index
    wire [9:0] word_addr = addr[11:2];

    // Asynchronous read
    assign rdata = mem_read ? mem[word_addr] : 32'b0;

    // Synchronous byte-enabled write
    always @(posedge clk) begin
        if (mem_write) begin
            if (wstrb[0])
                mem[word_addr][7:0] <= wdata[7:0];

            if (wstrb[1])
                mem[word_addr][15:8] <= wdata[15:8];

            if (wstrb[2])
                mem[word_addr][23:16] <= wdata[23:16];

            if (wstrb[3])
                mem[word_addr][31:24] <= wdata[31:24];
        end
    end

endmodule
