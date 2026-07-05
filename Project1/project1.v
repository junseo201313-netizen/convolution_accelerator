`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/25 19:26:23
// Design Name: 
// Module Name: project1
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

module project1(
    input clk,
    input rstb,
    input start,
    input layer_sel,
    input [31:0] pixel_in,
    output [31:0] pixel_out,
    output output_valid,
    output done
);
    wire active_layer;
    wire stream_valid;
    wire buffer_clear;
    wire [5:0] img_width;

    wire [7:0] win_1, win_2, win_3;
    wire [7:0] win_4, win_5, win_6;
    wire [7:0] win_7, win_8, win_9;
    wire win_valid;
    wire [31:0] gaussian_pixel;
    wire [31:0] sobel_pixel;
    wire [31:0] conv_pixel = active_layer ? sobel_pixel : gaussian_pixel;

    project1_ctrl u_ctrl (
        .clk(clk),
        .rstb(rstb),
        .start(start),
        .layer_sel(layer_sel),
        .win_valid(win_valid),
        .conv_pixel(conv_pixel),
        .active_layer(active_layer),
        .stream_valid(stream_valid),
        .buffer_clear(buffer_clear),
        .img_width(img_width),
        .pixel_out(pixel_out),
        .output_valid(output_valid),
        .done(done)
    );

    line_buffer_window u_window (
        .clk(clk),
        .rstb(rstb),
        .clear(buffer_clear),
        .in_valid(stream_valid),
        .img_width(img_width),
        .pixel_in(pixel_in[7:0]),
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

endmodule
