module top_conv #(
    parameter BW              = 8,
    parameter M_AXI_ADDRWIDTH = 32,
    parameter M_AXI_DATAWIDTH = 32
)(
    input                          clk,
    input                          rst_n,
    input                          start,
    output                         done,

    output [M_AXI_ADDRWIDTH-1:0]   m_axi_araddr,
    output                         m_axi_arvalid,
    input                          m_axi_arready,
    input  [M_AXI_DATAWIDTH-1:0]   m_axi_rdata,
    input                          m_axi_rvalid,
    output                         m_axi_rready,
    output [M_AXI_ADDRWIDTH-1:0]   m_axi_awaddr,
    output                         m_axi_awvalid,
    input                          m_axi_awready,
    output [M_AXI_DATAWIDTH-1:0]   m_axi_wdata,
    output [M_AXI_DATAWIDTH/8-1:0] m_axi_wstrb,
    output                         m_axi_wvalid,
    input                          m_axi_wready,
    input  [1:0]                   m_axi_bresp,
    input                          m_axi_bvalid,
    output                         m_axi_bready
);
    wire sw_start;
    wire [M_AXI_ADDRWIDTH-1:0] transfer_byte_i;   // transfer byte must be a multiple of 4 bytes
    wire [M_AXI_ADDRWIDTH-1:0] transfer_byte_o;   // transfer byte must be a multiple of 4 bytes
    wire [M_AXI_ADDRWIDTH-1:0] src_addr;
    wire [M_AXI_ADDRWIDTH-1:0] det_addr;
    wire                       layer_start;
    wire                       layer_sel;

    // addr (cal -> if)
    wire [M_AXI_ADDRWIDTH-1:0] araddr;
    wire                       arvalid;
    wire                       arready;
    wire [M_AXI_ADDRWIDTH-1:0] awaddr;
    wire                       awvalid;
    wire                       awready;
    // data (core <-> if)
    wire [M_AXI_DATAWIDTH-1:0] rdata;
    wire                       rvalid;
    wire                       rready;
    wire [M_AXI_DATAWIDTH-1:0] wdata;
    wire                       wvalid;
    wire                       wready;
    wire layer_done;
    wire ar_done;
    wire aw_done;

    sw_start_edge_detector u_start_pulse(.clk(clk), .rst_n(rst_n), .in(start), .out(sw_start));

    main_ctrl #(
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH)
    ) u_main_ctrl(
        .clk             (clk),
        .rst_n           (rst_n),
        .sw_start        (sw_start),
        .sw_done         (done),
        .layer_start     (layer_start),
        .layer_done      (layer_done),
        .layer_sel       (layer_sel),
        .transfer_byte_i (transfer_byte_i),
        .transfer_byte_o (transfer_byte_o),
        .src_addr        (src_addr),
        .det_addr        (det_addr)
    );



    // -------------------------------------------------------------------------------------------------------- //

    convolution_wrapper u_conv(         // convolution_wrapper -> Change it to your own convolution module
        .clk       (clk),
        .rst_n     (rst_n),
        .start     (layer_start),
        .layer_sel (layer_sel),
        .i_data    (rdata),
        .i_valid   (rvalid),
        .i_ready   (rready),
        .o_data    (wdata),
        .o_valid   (wvalid),
        .o_ready   (wready)
    );
    
    // -------------------------------------------------------------------------------------------------------- //





    addr_calculator #(
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH)
    ) ar_addr_cal(
        .clk           (clk),
        .rst_n         (rst_n),
        .start         (layer_start),
        .done          (ar_done),
        .transfer_byte (transfer_byte_i),
        .base_addr     (src_addr),
        .addr_data     (araddr),
        .addr_valid    (arvalid),
        .addr_ready    (arready)
    );


    addr_calculator #(
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH)
    ) aw_addr_cal(
        .clk           (clk),
        .rst_n         (rst_n),
        .start         (layer_start),
        .done          (aw_done),
        .transfer_byte (transfer_byte_o),
        .base_addr     (det_addr),
        .addr_data     (awaddr),
        .addr_valid    (awvalid),
        .addr_ready    (awready)
    );


    interface_wrapper #(
        .BW              (BW),
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH)
    ) m_axi_interface(
        .clk             (clk           ),
        .rst_n           (rst_n         ),
        .start           (layer_start   ),
        .transfer_byte_o (transfer_byte_o),
        .write_done      (layer_done    ),
        // core addr
        .s_araddr        (araddr        ),
        .s_arvalid       (arvalid       ),
        .s_arready       (arready       ),
        .s_awaddr        (awaddr        ),
        .s_awvalid       (awvalid       ),
        .s_awready       (awready       ),
        // core data
        .s_rdata         (rdata         ),
        .s_rvalid        (rvalid        ),
        .s_rready        (rready        ),
        .s_wdata         (wdata         ),
        .s_wvalid        (wvalid        ),
        .s_wready        (wready        ),

        // axi
        .m_axi_araddr    (m_axi_araddr  ),
        .m_axi_arvalid   (m_axi_arvalid ),
        .m_axi_arready   (m_axi_arready ),
        .m_axi_rdata     (m_axi_rdata   ),
        .m_axi_rvalid    (m_axi_rvalid  ),
        .m_axi_rready    (m_axi_rready  ),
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
