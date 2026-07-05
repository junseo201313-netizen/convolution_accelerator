`timescale 1ns/1ps

module sw_start_edge_detector (
    input  wire clk,
    input  wire rst_n,
    input  wire in,
    output wire out
);
    reg meta;
    reg sync;
    reg sync_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            meta   <= 1'b0;
            sync   <= 1'b0;
            sync_d <= 1'b0;
        end else begin
            meta   <= in;
            sync   <= meta;
            sync_d <= sync;
        end
    end

    assign out = (sync == 1'b1) && (sync_d == 1'b0);

endmodule
