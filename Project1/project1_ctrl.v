`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/25 20:04:43
// Design Name: 
// Module Name: project1_ctrl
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


module project1_ctrl(
    input clk,
    input rstb,
    input start,
    input layer_sel,
    input win_valid,
    input [31:0] conv_pixel,
    output reg active_layer,
    output stream_valid,
    output buffer_clear,
    output [5:0] img_width,
    output reg [31:0] pixel_out,
    output reg output_valid,
    output reg done
);
    localparam [10:0] IN_SIZE = 11'd1024;
    localparam [10:0] L1_IN_SIZE = 11'd900;
    localparam [9:0] L1_OUT_SIZE = 10'd900;
    localparam [9:0] L2_OUT_SIZE = 10'd784;

    localparam S_IDLE = 2'd0;
    localparam S_RUN  = 2'd1;
    localparam S_DONE = 2'd2;

    reg [1:0] state;
    reg [10:0] load_cnt;
    reg [9:0] out_cnt;

    wire [10:0] input_size = active_layer ? L1_IN_SIZE : IN_SIZE;
    wire [9:0] output_size = active_layer ? L2_OUT_SIZE : L1_OUT_SIZE;

    assign stream_valid = (state == S_RUN) && (load_cnt < input_size);
    assign buffer_clear = (state == S_DONE);
    assign img_width = active_layer ? 6'd30 : 6'd32;

    always @(posedge clk or negedge rstb) begin
        if (!rstb) begin
            state <= S_IDLE;
            active_layer <= 1'b0;
            load_cnt <= 11'd0;
            out_cnt <= 10'd0;
            pixel_out <= 32'd0;
            output_valid <= 1'b0;
            done <= 1'b0;
        end else begin
            output_valid <= 1'b0;
            done <= 1'b0;

            if ((state == S_RUN) && win_valid) begin
                pixel_out <= conv_pixel;
                output_valid <= 1'b1;

                if (out_cnt == output_size - 1'b1) begin
                    out_cnt <= 10'd0;
                    state <= S_DONE;
                end else begin
                    out_cnt <= out_cnt + 1'b1;
                end
            end

            case (state)
                S_IDLE: begin
                    load_cnt <= 11'd0;
                    out_cnt <= 10'd0;
                    if (start) begin
                        active_layer <= layer_sel;
                        state <= S_RUN;
                    end
                end

                S_RUN: begin
                    if (load_cnt < input_size) begin
                        load_cnt <= load_cnt + 1'b1;
                    end
                end

                S_DONE: begin
                    done <= 1'b1;
                    state <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end
endmodule
