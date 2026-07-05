`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/26 14:49:19
// Design Name: 
// Module Name: sobel_conv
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


module sobel_conv(
    input [7:0] in_1, input [7:0] in_2, input [7:0] in_3,
    input [7:0] in_4, input [7:0] in_5, input [7:0] in_6,
    input [7:0] in_7, input [7:0] in_8, input [7:0] in_9,
    output [31:0] pixel_out
);
    wire signed [15:0] p1 = {8'd0, in_1};
    wire signed [15:0] p2 = {8'd0, in_2};
    wire signed [15:0] p3 = {8'd0, in_3};
    wire signed [15:0] p4 = {8'd0, in_4};
    wire signed [15:0] p6 = {8'd0, in_6};
    wire signed [15:0] p7 = {8'd0, in_7};
    wire signed [15:0] p8 = {8'd0, in_8};
    wire signed [15:0] p9 = {8'd0, in_9};

    wire signed [15:0] gx = -p1 + p3 - (p4 <<< 1) + (p6 <<< 1) - p7 + p9;
    wire signed [15:0] gy = -p1 - (p2 <<< 1) - p3 + p7 + (p8 <<< 1) + p9;

    assign pixel_out = {gx, gy};
endmodule
