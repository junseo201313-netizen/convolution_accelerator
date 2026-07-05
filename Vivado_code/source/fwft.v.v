`timescale 1ns/1ps

///////////////////////////////////////////////
// - This FIFO is connected using combinational logic.
// - Type   : FWFT
// - input  : handshake
// - output : handshake
///////////////////////////////////////////////

// FWFT: First-Word Fall-Through
module fwft #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 8    // Outstanding
) (
    input clk,
    input rst_n,

    input                   s_valid,
    output                  s_ready,
    input [DATA_WIDTH-1:0]  s_data,

    output                  m_valid,
    input                   m_ready,
    output [DATA_WIDTH-1:0] m_data,

    output [$clog2(DEPTH+1)-1:0] fifo_cnt
);
    localparam ADDR_WIDTH = $clog2(DEPTH);
    localparam CNT_WIDTH  = $clog2(DEPTH + 1);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [ADDR_WIDTH-1:0] r_ptr, w_ptr;
    reg [CNT_WIDTH-1:0]  count;
    wire                 fifo_empty;
    wire                 fifo_full;

    wire do_write;
    wire do_read;

    assign fifo_empty = (count == 0);
    assign fifo_full  = (count == DEPTH);
    assign m_valid    = ~fifo_empty;
    assign s_ready    = ~fifo_full;

    assign do_write = (s_valid && !fifo_full);
    assign do_read  = (m_ready && !fifo_empty);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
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

    // Write operation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            w_ptr <= 0;
        end else begin
            if (do_write) begin
                mem[w_ptr] <= s_data;
                w_ptr <= (w_ptr == DEPTH-1) ? 0 : w_ptr + 1;
            end
        end
    end

    // Read operation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_ptr <= 0;
        end else begin
            if (do_read) begin
                r_ptr <= (r_ptr == DEPTH-1) ? 0 : r_ptr + 1;
            end
        end
    end

    assign m_data   = mem[r_ptr];
    assign fifo_cnt = count;

endmodule
