`timescale 1ns/1ps
`define USE_AXI_VIP
// `define RANDOM_TRANSACTION


import axi_vip_pkg::*;
import axi_vip_0_pkg::*;

module tb_project2();
    //=========================== AXI parameter ===========================
    parameter int BW              = 8;
    parameter int M_AXI_ADDRWIDTH = 32;
    parameter int M_AXI_DATAWIDTH = 32;

    //======================================================================
    //                              reg / wire
    //======================================================================
    localparam int unsigned NUM_INPUT_DATA  = 1024;
    localparam int unsigned NUM_LAYER1_DATA = 900;
    localparam int unsigned NUM_LAYER2_DATA = 784;

    localparam logic [31:0] SRC_BASE_ADDR  = 32'h8100_0000;
    localparam logic [31:0] DET_ADDR0      = 32'h8101_0000;
    localparam logic [31:0] DET_ADDR1      = 32'h8102_0000;

    localparam string MEM_DIR = "C:/Users/user/Desktop/soc_proj/";
    localparam string INPUT_MEM_PATH     = { MEM_DIR, "mem/input.mem" };
    localparam string LAYER1_MEM_PATH    = { MEM_DIR, "mem/sw_layer1_result.mem" };
    localparam string LAYER2_MEM_PATH    = { MEM_DIR, "mem/sw_layer2_result.mem" };
    localparam string HW_LAYER1_MEM_PATH = { MEM_DIR, "mem/proj2_hw_layer1_result.mem" };
    localparam string HW_LAYER2_MEM_PATH = { MEM_DIR, "mem/proj2_hw_layer2_result.mem" };

    logic [31:0] input_mem     [0:NUM_INPUT_DATA-1];
    logic [31:0] layer1_golden [0:NUM_LAYER1_DATA-1];
    logic [31:0] layer2_golden [0:NUM_LAYER2_DATA-1];

    // tb -> dma
    logic clk  = 0;
    logic rst_n = 0;
    reg                         start;
    wire                        done;

    //AXI4 master interface m00_axi
    // AW
    wire                         m00_axi_awvalid;
    wire                         m00_axi_awready;
    wire [M_AXI_ADDRWIDTH - 1:0] m00_axi_awaddr;

    // W
    wire                         m00_axi_wvalid;
    wire                         m00_axi_wready;
    wire [M_AXI_DATAWIDTH - 1:0] m00_axi_wdata;
    wire [M_AXI_DATAWIDTH/8-1:0] m00_axi_wstrb;

    // AR
    wire                         m00_axi_arvalid;
    wire                         m00_axi_arready;
    wire [M_AXI_ADDRWIDTH - 1:0] m00_axi_araddr;

    // R
    wire                         m00_axi_rvalid;
    wire                         m00_axi_rready;
    wire [M_AXI_DATAWIDTH - 1:0] m00_axi_rdata;

    // B
    wire                         m00_axi_bvalid;
    wire                         m00_axi_bready;
    wire [1:0]                   m00_axi_bresp;


    //======================================================================
    //                            DUT Instance
    //======================================================================
    // DUT
    top_conv #(
        .BW              (BW),
        .M_AXI_ADDRWIDTH (M_AXI_ADDRWIDTH),
        .M_AXI_DATAWIDTH (M_AXI_DATAWIDTH)
    ) dut(
        .clk              (clk),
        .rst_n            (rst_n),
        .start            (start),
        .done             (done),
        .m_axi_araddr     (m00_axi_araddr),
        .m_axi_arvalid    (m00_axi_arvalid),
        .m_axi_arready    (m00_axi_arready),
        .m_axi_rdata      (m00_axi_rdata),
        .m_axi_rvalid     (m00_axi_rvalid),
        .m_axi_rready     (m00_axi_rready),
        .m_axi_awaddr     (m00_axi_awaddr),
        .m_axi_awvalid    (m00_axi_awvalid),
        .m_axi_awready    (m00_axi_awready),
        .m_axi_wdata      (m00_axi_wdata),
        .m_axi_wvalid     (m00_axi_wvalid),
        .m_axi_wready     (m00_axi_wready),
        .m_axi_wstrb      (m00_axi_wstrb),
        .m_axi_bresp      (m00_axi_bresp),
        .m_axi_bvalid     (m00_axi_bvalid),
        .m_axi_bready     (m00_axi_bready)
    );


    // Slave MM VIP instantiation
    axi_vip_0 slv_axi_vip_0 (
        .aclk              ( clk              ),
        .aresetn           ( rst_n            ),
        .s_axi_awprot       (3'b000),
        .s_axi_arprot       (3'b000),
        .s_axi_awvalid     ( m00_axi_awvalid  ),
        .s_axi_awready     ( m00_axi_awready  ),
        .s_axi_awaddr      ( m00_axi_awaddr   ),
        .s_axi_wvalid      ( m00_axi_wvalid   ),
        .s_axi_wready      ( m00_axi_wready   ),
        .s_axi_wdata       ( m00_axi_wdata    ),
        .s_axi_wstrb       ( m00_axi_wstrb    ),
        .s_axi_arvalid     ( m00_axi_arvalid  ),
        .s_axi_arready     ( m00_axi_arready  ),
        .s_axi_araddr      ( m00_axi_araddr   ),
        .s_axi_rvalid      ( m00_axi_rvalid   ),
        .s_axi_rready      ( m00_axi_rready   ),
        .s_axi_rdata       ( m00_axi_rdata    ),
        .s_axi_bvalid      ( m00_axi_bvalid   ),
        .s_axi_bready      ( m00_axi_bready   ),
        .s_axi_bresp       ( m00_axi_bresp    )
);

    axi_vip_0_slv_mem_t   m00_axi;


    //======================================================================
    //                            Define tasks
    //======================================================================

    // 1-word write
    task automatic backdoor_memory_write_word (
        input logic [31:0] addr,
        input logic [31:0] data
    );
        logic [31:0] aligned_addr;
        logic [3:0]  full_strb;

        aligned_addr = {addr[31:2], 2'b00};     // ignore lsb
        full_strb    = 4'b1111;                 // use only full strobe

        m00_axi.mem_model.backdoor_memory_write(aligned_addr, data, full_strb);
    endtask

    // 1-word read
    task automatic backdoor_memory_read_word (
        input  logic [31:0] addr,
        output logic [31:0] data
    );
        logic [31:0] aligned_addr;

        aligned_addr = {addr[31:2], 2'b00};     // ignore lsb

        data = m00_axi.mem_model.backdoor_memory_read(aligned_addr);
    endtask


    // Start the control VIP, SLAVE memory models and AXI4-Stream.
    task automatic start_vips();
        axi_ready_gen rgen;

        m00_axi = new("m00_axi", slv_axi_vip_0.inst.IF);

        rgen = new("no_backpressure");
        rgen.set_ready_policy(XIL_AXI_READY_GEN_NO_BACKPRESSURE);
        m00_axi.wr_driver.set_awready_gen(rgen);
        m00_axi.wr_driver.set_wready_gen(rgen);
        m00_axi.rd_driver.set_arready_gen(rgen);

        m00_axi.start_slave();
    endtask

    //======================================================================
    //                         Main Function
    //======================================================================
    initial begin
        forever #10 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        #200;
        rst_n = 1;
    end

    initial begin : SAVE_HW_RESULT
        static integer fp;
        static logic [31:0] save_addr;
        static logic [31:0] save_data;

        //=======================================
        //         Dump Layer1 Output
        //=======================================
        @(posedge done);
        #200;

        fp = $fopen(HW_LAYER1_MEM_PATH, "w");
        save_addr = DET_ADDR0;

        for (int i=0; i<NUM_LAYER1_DATA; i++) begin
            backdoor_memory_read_word(save_addr, save_data);
            $fdisplay(fp, "%08h", {24'h0, save_data[7:0]});
            save_addr = save_addr + 4;
        end

        $fclose(fp);

        //=======================================
        //         Dump Layer2 Output
        //=======================================
        fp = $fopen(HW_LAYER2_MEM_PATH, "w");
        save_addr = DET_ADDR1;

        for (int j=0; j<NUM_LAYER2_DATA; j++) begin
            backdoor_memory_read_word(save_addr, save_data);
            $fdisplay(fp, "%04h%04h", save_data[31:16], save_data[15:0]);
            save_addr = save_addr + 4;
        end

        $fclose(fp);
    end


    initial begin : STIMULUS
        static logic [31:0] in_addr;
        static logic [31:0] out_addr;
        static logic [31:0] out_data;
        static int unsigned layer1_err_cnt;
        static int unsigned layer2_err_cnt;

        start = 0;

        @(posedge rst_n);
        repeat(2) @(posedge clk);

        $display("=============================================");
        $display("===== Test for verification AMBA System =====");
        $display("=============================================");

        start_vips();

        //======================================
        //         Memory Initialize
        //======================================
        $readmemh(INPUT_MEM_PATH,  input_mem);
        $readmemh(LAYER1_MEM_PATH, layer1_golden);
        $readmemh(LAYER2_MEM_PATH, layer2_golden);

        $display("Loading input data...");
        in_addr = SRC_BASE_ADDR;
        for (int i=0; i<NUM_INPUT_DATA; i++) begin
            backdoor_memory_write_word(in_addr, input_mem[i]);
            in_addr = in_addr + 4;
        end

        //======================================
        //          Run Layer1 + Layer2
        //======================================
        $display("Run convolution: src=0x%08h det0=0x%08h det1=0x%08h",
                 SRC_BASE_ADDR, DET_ADDR0, DET_ADDR1);
        repeat(10) @(posedge clk);
        #1;
        start = 1;

        @(posedge clk);
        #1;
        start = 0;

        @(posedge done);
        #200;

        //======================================
        //         Verify Layer1 Result
        //======================================
        layer1_err_cnt = 0;
        out_addr = DET_ADDR0;

        for (int j=0; j<NUM_LAYER1_DATA; j++) begin
            backdoor_memory_read_word(out_addr, out_data);

            if (out_data !== layer1_golden[j]) begin
                layer1_err_cnt++;
                $display("[LAYER1][FAIL] idx=%0d addr=0x%08h actual=0x%08h expected=0x%08h",
                         j, out_addr, out_data, layer1_golden[j]);
            end

            out_addr = out_addr + 4;
        end

        if (layer1_err_cnt == 0) begin
            $display("[LAYER1][PASS] %0d words matched.", NUM_LAYER1_DATA);
        end else begin
            $display("[LAYER1][FAIL] %0d mismatches.", layer1_err_cnt);
        end


        //======================================
        //         Verify Layer2 Result
        //======================================
        layer2_err_cnt = 0;
        out_addr = DET_ADDR1;
        for (int k=0; k<NUM_LAYER2_DATA; k++) begin
            backdoor_memory_read_word(out_addr, out_data);

            if (out_data !== layer2_golden[k]) begin
                layer2_err_cnt++;
                $display("[LAYER2][FAIL] idx=%0d addr=0x%08h actual=0x%08h expected=0x%08h",
                         k, out_addr, out_data, layer2_golden[k]);
            end

            out_addr = out_addr + 4;
        end

        if (layer2_err_cnt == 0) begin
            $display("[LAYER2][PASS] %0d words matched.", NUM_LAYER2_DATA);
        end else begin
            $display("[LAYER2][FAIL] %0d mismatches.", layer2_err_cnt);
        end

        if ((layer1_err_cnt == 0) && (layer2_err_cnt == 0))
            $display("[TB][PASS]");
        else
            $display("[TB][FAIL] layer1_err=%0d layer2_err=%0d", layer1_err_cnt, layer2_err_cnt);

        #100;
        $finish;
    end

endmodule
