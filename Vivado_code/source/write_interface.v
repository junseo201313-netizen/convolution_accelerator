module write_interface #(
    parameter BW              = 8,
    parameter M_AXI_DATAWIDTH = 32,
    parameter M_AXI_ADDRWIDTH = 32
)(
    input                           clk,
    input                           rst_n,
    input                           start,
    input   [M_AXI_ADDRWIDTH-1:0]   transfer_byte,
    output                          write_done,

    // core
    input   [M_AXI_ADDRWIDTH-1:0]   s_awaddr,
    input                           s_awvalid,
    output                          s_awready,
    input   [M_AXI_DATAWIDTH-1:0]   s_wdata,
    input                           s_wvalid,
    output                          s_wready,

    // AW Channel
    output  [M_AXI_ADDRWIDTH-1:0]   m_axi_awaddr,
    output                          m_axi_awvalid,
    input                           m_axi_awready,

    // W Channel
    output  [M_AXI_DATAWIDTH-1:0]   m_axi_wdata,
    output  [M_AXI_DATAWIDTH/8-1:0] m_axi_wstrb,
    output                          m_axi_wvalid,
    input                           m_axi_wready,

    // B Channel
    input   [1:0]                   m_axi_bresp,
    input                           m_axi_bvalid,
    output                          m_axi_bready
);
    localparam BYTE_PER_BEAT     = M_AXI_DATAWIDTH / 8;     // bytes per 1 hand shake
    localparam BYTE_PER_BEAT_LOG = $clog2(BYTE_PER_BEAT);   // log for dividing

    reg  [M_AXI_ADDRWIDTH-1:0] total_hs;
    reg  [M_AXI_ADDRWIDTH-1:0] b_hs_cnt;

    assign m_axi_wstrb = {(M_AXI_DATAWIDTH/8){1'b1}};

    //================== generate done signal ==================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            total_hs <= 0;
        end else begin
            if (start) begin
                total_hs <= transfer_byte >> BYTE_PER_BEAT_LOG;    // (transfer_byte / BYTE_PER_BEAT)
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            b_hs_cnt <= 0;
        end else begin
            if      (write_done)   b_hs_cnt <= 0;
            else if (m_axi_bvalid) b_hs_cnt <= b_hs_cnt + 1;
        end
    end

    assign m_axi_bready = 1'b1;
    assign write_done   = (b_hs_cnt == (total_hs-1)) & m_axi_bvalid;

    //====================== aw & w fifo ======================
    fwft #(
        .DATA_WIDTH (M_AXI_ADDRWIDTH),
        .DEPTH      (4)
    ) aw_fifo(
        .clk        (clk),
        .rst_n      (rst_n),
        // core
        .s_data     (s_awaddr),
        .s_valid    (s_awvalid),
        .s_ready    (s_awready),
        // dram
        .m_data     (m_axi_awaddr),
        .m_valid    (m_axi_awvalid),
        .m_ready    (m_axi_awready),
        .fifo_cnt   ()
    );

    fwft #(
        .DATA_WIDTH (M_AXI_DATAWIDTH),
        .DEPTH      (4)
    ) w_fifo(
        .clk        (clk),
        .rst_n      (rst_n),
        // dram
        .s_data     (s_wdata),
        .s_valid    (s_wvalid),
        .s_ready    (s_wready),
        // core
        .m_data     (m_axi_wdata),
        .m_valid    (m_axi_wvalid),
        .m_ready    (m_axi_wready),
        .fifo_cnt   ()
    );

endmodule
