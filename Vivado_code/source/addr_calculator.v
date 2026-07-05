module addr_calculator #(
    parameter M_AXI_DATAWIDTH = 32,
    parameter M_AXI_ADDRWIDTH = 32
)(
    input                        clk,
    input                        rst_n,
    input                        start,
    output                       done,

    input  [M_AXI_ADDRWIDTH-1:0] transfer_byte,
    input  [M_AXI_ADDRWIDTH-1:0] base_addr,

    output [M_AXI_ADDRWIDTH-1:0] addr_data,
    output                       addr_valid,
    input                        addr_ready
);
    localparam BYTE_PER_BEAT = M_AXI_DATAWIDTH / 8;     // bytes per 1 hand shake

    reg  RUN;
    reg  [M_AXI_ADDRWIDTH-1:0] transfer_byte_reg;
    reg  [M_AXI_ADDRWIDTH-1:0] base_addr_reg;
    reg  [M_AXI_ADDRWIDTH-1:0] addr_cnt;
    wire                       addr_hs;

    // latch
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            transfer_byte_reg <= 0;
            base_addr_reg     <= 0;
        end else begin
            if (start) begin
                transfer_byte_reg <= transfer_byte;
                base_addr_reg     <= base_addr;
            end
        end
    end

    // fsm
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            RUN <= 0;
        end else begin
            if      (start) RUN <= 1;
            else if (done)  RUN <= 0;
        end
    end

    // counter
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            addr_cnt <= 0;
        end else begin
            if (done) begin
                addr_cnt <= 0;
            end else if (addr_hs) begin
                addr_cnt <= addr_cnt + BYTE_PER_BEAT;
            end
        end
    end

    assign addr_data  = base_addr_reg + addr_cnt;
    assign addr_valid = RUN;
    assign addr_hs    = addr_valid & addr_ready;
    assign done       = (addr_cnt == (transfer_byte_reg - BYTE_PER_BEAT)) & addr_hs;

endmodule
