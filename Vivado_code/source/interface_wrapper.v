module interface_wrapper #(
    parameter BW              = 8,
    parameter M_AXI_ADDRWIDTH = 32,
    parameter M_AXI_DATAWIDTH = 32
)(
    input                           clk,
    input                           rst_n,
    input                           start,
    input [M_AXI_ADDRWIDTH-1:0]     transfer_byte_o,
    output                          write_done,
    // core
    output  [M_AXI_DATAWIDTH-1:0]   s_rdata,
    output                          s_rvalid,
    input                           s_rready,
    input   [M_AXI_ADDRWIDTH-1:0]   s_araddr,
    input                           s_arvalid,
    output                          s_arready,
    input   [M_AXI_ADDRWIDTH-1:0]   s_awaddr,
    input                           s_awvalid,
    output                          s_awready,
    input   [M_AXI_DATAWIDTH-1:0]   s_wdata,
    input                           s_wvalid,
    output                          s_wready,

    // AR Channel
    output  [M_AXI_ADDRWIDTH-1:0]   m_axi_araddr,
    output                          m_axi_arvalid,
    input                           m_axi_arready,

    // R Channel
    input   [M_AXI_DATAWIDTH-1:0]   m_axi_rdata,
    input                           m_axi_rvalid,
    output                          m_axi_rready,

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
    read_interface #(
        .BW              (BW),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH),
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH)
    ) read_if(
        .clk             (clk           ),
        .rst_n           (rst_n         ),
        .s_araddr        (s_araddr      ),
        .s_arvalid       (s_arvalid     ),
        .s_arready       (s_arready     ),
        .m_axi_araddr    (m_axi_araddr  ),
        .m_axi_arvalid   (m_axi_arvalid ),
        .m_axi_arready   (m_axi_arready ),
        .m_axi_rdata     (m_axi_rdata   ),
        .m_axi_rvalid    (m_axi_rvalid  ),
        .m_axi_rready    (m_axi_rready  ),
        .s_rdata         (s_rdata       ),
        .s_rvalid        (s_rvalid      ),
        .s_rready        (s_rready      )
    );

    write_interface #(
        .BW              (BW),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH),
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH)
    ) write_if(
        .clk             (clk           ),
        .rst_n           (rst_n         ),
        .start           (start         ),
        .transfer_byte   (transfer_byte_o),
        .write_done      (write_done    ),
        .s_awaddr        (s_awaddr      ),
        .s_awvalid       (s_awvalid     ),
        .s_awready       (s_awready     ),
        .s_wdata         (s_wdata       ),
        .s_wvalid        (s_wvalid      ),
        .s_wready        (s_wready      ),
        .m_axi_awaddr    (m_axi_awaddr  ),
        .m_axi_awvalid   (m_axi_awvalid ),
        .m_axi_awready   (m_axi_awready ),
        .m_axi_wdata     (m_axi_wdata   ),
        .m_axi_wstrb     (m_axi_wstrb   ),
        .m_axi_wvalid    (m_axi_wvalid  ),
        .m_axi_wready    (m_axi_wready  ),
        .m_axi_bresp     (m_axi_bresp   ),
        .m_axi_bvalid    (m_axi_bvalid  ),
        .m_axi_bready    (m_axi_bready  )
    );

endmodule
