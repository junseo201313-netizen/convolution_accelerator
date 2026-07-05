module read_interface #(
    parameter BW              = 8,
    parameter M_AXI_DATAWIDTH = 256,
    parameter M_AXI_ADDRWIDTH = 256
)(
    input                         clk,
    input                         rst_n,

    // core
    input   [M_AXI_ADDRWIDTH-1:0] s_araddr,
    input                         s_arvalid,
    output                        s_arready,

    // AR Channel
    output  [M_AXI_ADDRWIDTH-1:0] m_axi_araddr,
    output                        m_axi_arvalid,
    input                         m_axi_arready,

    // R Channel
    input   [M_AXI_DATAWIDTH-1:0] m_axi_rdata,
    input                         m_axi_rvalid,
    output                        m_axi_rready,

    // core
    output  [M_AXI_DATAWIDTH-1:0] s_rdata,
    output                        s_rvalid,
    input                         s_rready
);
    fwft #(
        .DATA_WIDTH (M_AXI_ADDRWIDTH),
        .DEPTH      (4)
    ) ar_fifo(
        .clk        (clk),
        .rst_n      (rst_n),
        // core
        .s_data     (s_araddr),
        .s_valid    (s_arvalid),
        .s_ready    (s_arready),
        // dram
        .m_data     (m_axi_araddr),
        .m_valid    (m_axi_arvalid),
        .m_ready    (m_axi_arready),
        .fifo_cnt   ()
    );

    fwft #(
        .DATA_WIDTH (M_AXI_DATAWIDTH),
        .DEPTH      (4)
    ) r_fifo(
        .clk        (clk),
        .rst_n      (rst_n),
        // dram
        .s_data     (m_axi_rdata),
        .s_valid    (m_axi_rvalid),
        .s_ready    (m_axi_rready),
        // core
        .m_data     (s_rdata),
        .m_valid    (s_rvalid),
        .m_ready    (s_rready),
        .fifo_cnt   ()
    );

endmodule
