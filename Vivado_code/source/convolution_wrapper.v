`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/26 14:47:06
// Design Name: 
// Module Name: convolution_wrapper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module convolution_wrapper(
    input clk,
    input rst_n,
    input start,
    input layer_sel,

    input [31:0] i_data,
    input i_valid,
    output i_ready,

    output [31:0] o_data,
    output o_valid,
    input o_ready
);
    localparam [10:0] IN_SIZE = 11'd1024;
    localparam [10:0] L1_IN_SIZE = 11'd900;
    localparam [9:0] L1_OUT_SIZE = 10'd900;
    localparam [9:0] L2_OUT_SIZE = 10'd784;

    localparam S_IDLE = 2'd0;
    localparam S_RUN  = 2'd1;
    localparam S_DONE = 2'd2;

    reg [1:0] state;
    reg active_layer;
    reg [10:0] in_cnt;
    reg [9:0] out_cnt;
    reg [31:0] out_data_reg;
    reg out_valid_reg;

    wire [10:0] input_size = active_layer ? L1_IN_SIZE : IN_SIZE;
    wire [9:0] output_size = active_layer ? L2_OUT_SIZE : L1_OUT_SIZE;
    wire [5:0] img_width = active_layer ? 6'd30 : 6'd32;

    // Backpressure policy:
    // If the downstream output word is waiting, stop accepting new input.
    // This prevents a valid convolution result from being overwritten.
    assign i_ready = (state == S_RUN) &&
                     (in_cnt < input_size) &&
                     (!out_valid_reg || o_ready);

    wire input_hs = i_valid && i_ready;
    wire output_hs = out_valid_reg && o_ready;
    wire buffer_clear = (state == S_IDLE) || (state == S_DONE);

    wire [7:0] win_1, win_2, win_3;
    wire [7:0] win_4, win_5, win_6;
    wire [7:0] win_7, win_8, win_9;
    wire win_valid;
    wire [31:0] gaussian_pixel;
    wire [31:0] sobel_pixel;
    wire [31:0] conv_pixel = active_layer ? sobel_pixel : gaussian_pixel;

    assign o_data = out_data_reg;
    assign o_valid = out_valid_reg;

    line_buffer_window u_window (
        .clk(clk),
        .rstb(rst_n),
        .clear(buffer_clear),
        .in_valid(input_hs),
        .img_width(img_width),
        .pixel_in(i_data[7:0]),
        .win_1(win_1), .win_2(win_2), .win_3(win_3),
        .win_4(win_4), .win_5(win_5), .win_6(win_6),
        .win_7(win_7), .win_8(win_8), .win_9(win_9),
        .win_valid(win_valid)
    );

    gaussian_conv u_gaussian (
        .in_1(win_1), .in_2(win_2), .in_3(win_3),
        .in_4(win_4), .in_5(win_5), .in_6(win_6),
        .in_7(win_7), .in_8(win_8), .in_9(win_9),
        .pixel_out(gaussian_pixel)
    );

    sobel_conv u_sobel (
        .in_1(win_1), .in_2(win_2), .in_3(win_3),
        .in_4(win_4), .in_5(win_5), .in_6(win_6),
        .in_7(win_7), .in_8(win_8), .in_9(win_9),
        .pixel_out(sobel_pixel)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
            active_layer <= 1'b0;
            in_cnt <= 11'd0;
            out_cnt <= 10'd0;
            out_data_reg <= 32'd0;
            out_valid_reg <= 1'b0;
        end else begin
            if (output_hs) begin
                out_valid_reg <= 1'b0;
            end

            if ((state == S_RUN) && win_valid && (!out_valid_reg || o_ready)) begin
                out_data_reg <= conv_pixel;
                out_valid_reg <= 1'b1;

                if (out_cnt == output_size - 1'b1) begin
                    out_cnt <= 10'd0;
                    state <= S_DONE;
                end else begin
                    out_cnt <= out_cnt + 1'b1;
                end
            end

            case (state)
                S_IDLE: begin
                    in_cnt <= 11'd0;
                    out_cnt <= 10'd0;
                    out_valid_reg <= 1'b0;
                    if (start) begin
                        active_layer <= layer_sel;
                        state <= S_RUN;
                    end
                end

                S_RUN: begin
                    if (input_hs) begin
                        in_cnt <= in_cnt + 1'b1;
                    end
                end

                S_DONE: begin
                    // Wait for the last output word to be consumed, then allow
                    // main_ctrl to launch the next layer with a fresh buffer.
                    if (!out_valid_reg || o_ready) begin
                        state <= S_IDLE;
                    end
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end
endmodule
