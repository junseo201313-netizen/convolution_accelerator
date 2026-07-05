`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/26 14:48:36
// Design Name: 
// Module Name: line_buffer_window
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


module line_buffer_window #(
    parameter MAX_WIDTH = 32
)(
    input clk,
    input rstb,
    input clear,
    input in_valid,
    input [5:0] img_width,
    input [7:0] pixel_in,

    // 3x3 window 출력
    // 이 코드 기준 배치는 대략 이렇게 보면 됨
    //
    // win_1 win_2 win_3   <- 두 줄 위 row-2
    // win_4 win_5 win_6   <- 한 줄 위 row-1
    // win_7 win_8 win_9   <- 현재 줄 row
    //
    output reg [7:0] win_1, output reg [7:0] win_2, output reg [7:0] win_3,
    output reg [7:0] win_4, output reg [7:0] win_5, output reg [7:0] win_6,
    output reg [7:0] win_7, output reg [7:0] win_8, output reg [7:0] win_9,
    output reg win_valid
);

    // line0: 바로 이전 줄(row-1)을 저장하는 버퍼
    // line1: 두 줄 전(row-2)을 저장하는 버퍼
    reg [7:0] line0 [0:MAX_WIDTH-1];
    reg [7:0] line1 [0:MAX_WIDTH-1];

    // 현재 입력 pixel_in이 이미지의 몇 번째 row, col인지 세는 카운터
    reg [5:0] row;
    reg [5:0] col;
    integer i;

    // 현재 col 위치에서 line0에 저장돼 있던 값
    // 즉, 현재 pixel_in보다 한 줄 위의 픽셀
    wire [7:0] prev_row_pixel = line0[col];

    // 현재 col 위치에서 line1에 저장돼 있던 값
    // 즉, 현재 pixel_in보다 두 줄 위의 픽셀
    wire [7:0] prev2_row_pixel = line1[col];

    // 현재 열이 마지막 열인지 확인
    wire at_line_end = (col == img_width - 1'b1);

    always @(posedge clk or negedge rstb) begin
        if (!rstb) begin
            row <= 6'd0;
            col <= 6'd0;

            win_1 <= 8'd0; win_2 <= 8'd0; win_3 <= 8'd0;
            win_4 <= 8'd0; win_5 <= 8'd0; win_6 <= 8'd0;
            win_7 <= 8'd0; win_8 <= 8'd0; win_9 <= 8'd0;

            win_valid <= 1'b0;

            // line buffer 초기화
            for (i = 0; i < MAX_WIDTH; i = i + 1) begin
                line0[i] <= 8'd0;
                line1[i] <= 8'd0;
            end

        end else if (clear) begin
            row <= 6'd0;
            col <= 6'd0;

            win_1 <= 8'd0; win_2 <= 8'd0; win_3 <= 8'd0;
            win_4 <= 8'd0; win_5 <= 8'd0; win_6 <= 8'd0;
            win_7 <= 8'd0; win_8 <= 8'd0; win_9 <= 8'd0;

            win_valid <= 1'b0;

            for (i = 0; i < MAX_WIDTH; i = i + 1) begin
                line0[i] <= 8'd0;
                line1[i] <= 8'd0;
            end

        end else if (in_valid) begin

            // =========================
            // 1) window register shift
            // =========================
            //
            // 두 줄 위(row-2) 픽셀들이 들어가는 줄
            // 기존 win_2가 win_1로 이동
            // 기존 win_3가 win_2로 이동
            // line1[col]에서 나온 두 줄 위 픽셀이 win_3으로 들어감
            win_1 <= win_2;
            win_2 <= win_3;
            win_3 <= prev2_row_pixel;

            // 한 줄 위(row-1) 픽셀들이 들어가는 줄
            // 기존 win_5가 win_4로 이동
            // 기존 win_6이 win_5로 이동
            // line0[col]에서 나온 한 줄 위 픽셀이 win_6으로 들어감
            win_4 <= win_5;
            win_5 <= win_6;
            win_6 <= prev_row_pixel;

            // 현재 줄(row) 픽셀들이 들어가는 줄
            // 기존 win_8이 win_7로 이동
            // 기존 win_9가 win_8로 이동
            // 지금 들어온 pixel_in이 win_9로 들어감
            win_7 <= win_8;
            win_8 <= win_9;
            win_9 <= pixel_in;


            // =========================
            // 2) line buffer update
            // =========================
            //
            // 여기서 헷갈리면 안 됨.
            //
            // line1[col] <= prev_row_pixel;
            // line0[col] <= pixel_in;
            //
            // 이 둘은 "지금 바로 window에 쓰려고 저장"하는 게 아님.
            // 다음 행, 그 다음 행에서 쓰려고 저장하는 것임.
            //
            // 현재 col 위치에 대해:
            //
            // 기존 line0[col] = 한 줄 위 픽셀
            // 기존 line1[col] = 두 줄 위 픽셀
            //
            // 이 클럭에서 window는 기존 line0/line1 값을 읽고,
            // 클럭 끝에서 line buffer를 새 값으로 갱신함.
            //
            // line1[col]에는 기존 line0[col] 값을 넣음
            // 즉, 방금까지 "한 줄 위"였던 값이 이제 "두 줄 위"가 됨
            line1[col] <= prev_row_pixel;

            // line0[col]에는 현재 pixel_in을 저장
            // 즉, 지금 현재 줄 픽셀이 나중에 다음 row에서 "한 줄 위 픽셀"로 사용됨
            line0[col] <= pixel_in;


            // =========================
            // 3) window valid
            // =========================
            //
            // 3x3 window가 완성되려면
            // 최소 row가 2 이상, col이 2 이상이어야 함.
            //
            // row 0, row 1에서는 위쪽 두 줄이 부족함
            // col 0, col 1에서는 왼쪽 두 칸이 부족함
            win_valid <= (row >= 6'd2) && (col >= 6'd2);


            // =========================
            // 4) row, col counter update
            // =========================
            //
            // 한 줄 끝까지 갔으면 col을 0으로 돌리고 row 증가
            if (at_line_end) begin
                col <= 6'd0;
                row <= row + 1'b1;
            end else begin
                col <= col + 1'b1;
            end

        end else begin
            // 입력이 유효하지 않으면 window도 유효하지 않음
            win_valid <= 1'b0;
        end
    end
endmodule