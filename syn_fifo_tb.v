`timescale 1ns/1ps

module fifo_tb;

reg clk, rst, wr_en, rd_en;
reg [7:0] data_in;
wire [7:0] data_out;
wire full, empty;

fifo uut (
    .clk(clk),
    .rst(rst),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);

// CLOCK GENERATION
always #5 clk = ~clk;

initial begin
    clk = 0;
    rst = 1;
    wr_en = 0;
    rd_en = 0;
    data_in = 0;

    #10 rst = 0;

    // WRITE DATA
    #10;
    wr_en = 1;
    repeat (10) begin
        #10 data_in = data_in + 1;
    end

    wr_en = 0;

    // READ DATA
    #20;
    rd_en = 1;
    #100;

    rd_en = 0;

    #20 $finish;
end

endmodule