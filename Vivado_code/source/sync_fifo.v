`timescale 1ns/1ps
`default_nettype none

///////////////////////////////////////////////
// - Classic sync fifo.
// - input  : syncronous
// - output : syncronous
///////////////////////////////////////////////

module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 10
)(
    input  wire clk,
    input  wire rst,

    input  wire [DATA_WIDTH-1:0]      w_data,
    input  wire                       w_en,
    output reg  [DATA_WIDTH-1:0]      r_data,
    input  wire                       r_en,
    output reg                        r_data_valid,
    output wire                       fifo_empty,
    output wire                       fifo_full,
    output wire [$clog2(DEPTH+1)-1:0] fifo_cnt
);
    localparam ADDR_WIDTH = $clog2(DEPTH);
    localparam CNT_WIDTH  = $clog2(DEPTH+1);  // +1 to distinguish full/empty

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] r_ptr, w_ptr;
    reg [CNT_WIDTH-1:0]  count;         // actual data count in FIFO
    wire do_read, do_write;

    // Empty and Full flags
    assign fifo_empty = (count == 0);
    assign fifo_full  = (count == DEPTH);
    assign do_read    = r_en && !fifo_empty;
    assign do_write   = w_en && !fifo_full;

    //============= Data count =============
    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
        end else begin
            case ({do_write, do_read})
                2'b01: count <= count - 1;  // only read
                2'b10: count <= count + 1;  // only write
                2'b11: count <= count;      // read and write simultaneously
                2'b00: count <= count;      // no operation
                default: begin end
            endcase
        end
    end

    //=========== Write operation ===========
    always @(posedge clk) begin
        if (rst) begin
            w_ptr <= 0;
        end else begin
            if (do_write) begin
                w_ptr <= (w_ptr == DEPTH-1) ? 0 : w_ptr + 1;
            end
        end
    end

    always @(posedge clk) begin
        if (do_write) begin
            mem[w_ptr] <= w_data;
        end
    end

    //=========== Read operation ===========
    always @(posedge clk) begin
        if (rst) begin
            r_ptr <= 0;
            r_data_valid <= 0;
        end else begin
            if (do_read) begin
                r_ptr        <= (r_ptr == DEPTH-1) ? 0 : r_ptr + 1;
                r_data_valid <= 1;
            end else begin
                r_data_valid <= 0;
            end
        end
    end

    always @(posedge clk) begin
        if (do_read) begin
            r_data <= mem[r_ptr];
        end
    end

    assign fifo_cnt = count;

endmodule

`default_nettype wire
