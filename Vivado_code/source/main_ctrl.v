`timescale 1ns/1ps

module main_ctrl #(
    parameter M_AXI_ADDRWIDTH = 32
)(
    input  wire clk,
    input  wire rst_n,
    input  wire sw_start,
    output wire sw_done,

    output reg  layer_start,
    input  wire layer_done,
    output reg  layer_sel,

    output reg [M_AXI_ADDRWIDTH-1:0] transfer_byte_i,
    output reg [M_AXI_ADDRWIDTH-1:0] transfer_byte_o,
    output reg [M_AXI_ADDRWIDTH-1:0] src_addr,
    output reg [M_AXI_ADDRWIDTH-1:0] det_addr
);
    localparam NUM_INPUT_DATA  = 1024;
    localparam NUM_LAYER1_DATA = 900;
    localparam NUM_LAYER2_DATA = 784;

    localparam [31:0] SRC_BASE_ADDR  = 32'h8100_0000; // 1024 words, 0x1000 bytes
    localparam [31:0] DET_ADDR0      = 32'h8101_0000; // 900 words, 0x0e10 bytes
    localparam [31:0] DET_ADDR1      = 32'h8102_0000; // 784 words, 0x0c40 bytes

    localparam IDLE   = 2'b00;
    localparam LAYER1 = 2'b01;
    localparam LAYER2 = 2'b10;
    localparam DONE   = 2'b11;

    wire layer1_start_pulse;
    wire layer2_start_pulse;

    
    reg [1:0] state;
    reg [1:0] next_state;

    // 1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end

    // 2
    always @(*) begin
        next_state = state;
        case (state)
            IDLE   : if (sw_start)   next_state = LAYER1;
            LAYER1 : if (layer_done) next_state = LAYER2;
            LAYER2 : if (layer_done) next_state = DONE;
            DONE   : if (sw_start)   next_state = LAYER1;
            default: next_state = IDLE;
        endcase
    end

    // 3
    // generate layer start
    assign layer1_start_pulse = (next_state == LAYER1) && (state != LAYER1);
    assign layer2_start_pulse = (next_state == LAYER2) && (state != LAYER2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            layer_start <= 1'b0;
        end else begin
            if (layer1_start_pulse || layer2_start_pulse)
                layer_start <= 1'b1;
            else
                layer_start <= 1'b0;
        end
    end

    // generate layer configuration
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            layer_sel       <= 1'b0;
            transfer_byte_i <= 32'd0;
            transfer_byte_o <= 32'd0;
            src_addr        <= 32'd0;
            det_addr        <= 32'd0;
        end else begin
            if (next_state == LAYER1) begin
                layer_sel       <= 1'b0;
                transfer_byte_i <= (NUM_INPUT_DATA  * 4);
                transfer_byte_o <= (NUM_LAYER1_DATA * 4);
                src_addr        <= SRC_BASE_ADDR;
                det_addr        <= DET_ADDR0;
            end
            else if (next_state == LAYER2) begin
                transfer_byte_i <= (NUM_LAYER1_DATA * 4);
                transfer_byte_o <= (NUM_LAYER2_DATA * 4);
                src_addr        <= DET_ADDR0;
                det_addr        <= DET_ADDR1;
                layer_sel       <= 1'b1;
            end
            else begin
                transfer_byte_i <= 32'd0;
                transfer_byte_o <= 32'd0;
                src_addr        <= 32'd0;
                det_addr        <= 32'd0;
                layer_sel       <= 1'b0;
            end
        end
    end

    assign sw_done = (state == DONE);

endmodule
