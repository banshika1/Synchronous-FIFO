module fifo (
    input clk,
    input rst,
    input wr_en,
    input rd_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output full,
    output empty
);

reg [7:0] mem [15:0];   // 16-depth FIFO

reg [4:0] w_ptr, r_ptr; // 5-bit to detect full

// WRITE LOGIC
always @(posedge clk or posedge rst) begin
    if (rst)
        w_ptr <= 0;
    else if (wr_en && !full) begin
        mem[w_ptr[3:0]] <= data_in;
        w_ptr <= w_ptr + 1;
    end
end

// READ LOGIC
always @(posedge clk or posedge rst) begin
    if (rst) begin
        r_ptr <= 0;
        data_out <= 0;
    end
    else if (rd_en && !empty) begin
        data_out <= mem[r_ptr[3:0]];
        r_ptr <= r_ptr + 1;
    end
end

// STATUS FLAGS
assign full  = (w_ptr == {~r_ptr[4], r_ptr[3:0]});
assign empty = (w_ptr == r_ptr);

endmodule