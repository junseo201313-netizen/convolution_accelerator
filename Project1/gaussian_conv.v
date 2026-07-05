`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/26 14:49:06
// Design Name: 
// Module Name: gaussian_conv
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


module gaussian_conv(
    input [7:0] in_1, input [7:0] in_2, input [7:0] in_3,
    input [7:0] in_4, input [7:0] in_5, input [7:0] in_6,
    input [7:0] in_7, input [7:0] in_8, input [7:0] in_9,
    output [31:0] pixel_out
);
    wire [11:0] p1 = {4'd0, in_1};
    wire [11:0] p2 = {4'd0, in_2};
    wire [11:0] p3 = {4'd0, in_3};
    wire [11:0] p4 = {4'd0, in_4};
    wire [11:0] p5 = {4'd0, in_5};
    wire [11:0] p6 = {4'd0, in_6};
    wire [11:0] p7 = {4'd0, in_7};
    wire [11:0] p8 = {4'd0, in_8};
    wire [11:0] p9 = {4'd0, in_9};

    wire [11:0] sum = p1 + (p2 << 1) + p3 +
                      (p4 << 1) + (p5 << 2) + (p6 << 1) +
                      p7 + (p8 << 1) + p9;

    assign pixel_out = {24'd0, sum[11:4]};
endmodule
