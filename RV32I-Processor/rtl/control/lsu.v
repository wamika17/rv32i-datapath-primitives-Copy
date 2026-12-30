
module lsu (
    input  wire        mem_write,
    input  wire [2:0]  funct3,
    input  wire [1:0]  addr_lsb,
    input  wire [31:0] store_data,
    input  wire [31:0] mem_rdata,

    output reg  [31:0] mem_wdata,
    output reg  [3:0]  wstrb,
    output reg  [31:0] load_data
);

    reg [7:0] selected_byte;
    reg [15:0] selected_half;

    always @(*) begin
        // Default safe values
        mem_wdata = 32'b0;
        wstrb = 4'b0000;

        // STORE SIDE
        if (mem_write) begin
            case (funct3)

                // SB
                3'b000: begin
                    mem_wdata = store_data << (8 * addr_lsb);
                    wstrb = 4'b0001 << addr_lsb;
                end

                // SH - only aligned halfwords
                3'b001: begin
                    if (addr_lsb[0] == 1'b0) begin
                        mem_wdata = store_data << (16 * addr_lsb[1]);
                        wstrb = addr_lsb[1] ? 4'b1100 : 4'b0011;
                    end
                end

                // SW - only aligned words
                3'b010: begin
                    if (addr_lsb == 2'b00) begin
                        mem_wdata = store_data;
                        wstrb = 4'b1111;
                    end
                end

                default: begin
                    mem_wdata = 32'b0;
                    wstrb = 4'b0000;
                end

            endcase
        end

        // LOAD SIDE
        selected_byte = 8'b0;
        selected_half = 16'b0;
        load_data = 32'b0;

        case (addr_lsb)
            2'b00: selected_byte = mem_rdata[7:0];
            2'b01: selected_byte = mem_rdata[15:8];
            2'b10: selected_byte = mem_rdata[23:16];
            2'b11: selected_byte = mem_rdata[31:24];
        endcase

        if (addr_lsb[1] == 1'b0)
            selected_half = mem_rdata[15:0];
        else
            selected_half = mem_rdata[31:16];

        case (funct3)

            // LB
            3'b000: load_data = {{24{selected_byte[7]}}, selected_byte};

            // LH - aligned halfword only
            3'b001: begin
                if (addr_lsb[0] == 1'b0)
                    load_data = {{16{selected_half[15]}}, selected_half};
            end

            // LW - aligned word only
            3'b010: begin
                if (addr_lsb == 2'b00)
                    load_data = mem_rdata;
            end

            // LBU
            3'b100: load_data = {24'b0, selected_byte};

            // LHU
            3'b101: begin
                if (addr_lsb[0] == 1'b0)
                    load_data = {16'b0, selected_half};
            end

            default: load_data = 32'b0;

        endcase
    end

endmodule
