module CRC8(
    input        clk,
    input        rst,
    input  [7:0] data_in,
    input        data_valid,
    output [7:0] crc_out
);

reg [7:0] crc_reg;
wire [7:0] crc_next;

assign crc_out = crc_reg;

assign crc_next = data_in ^ crc_reg;

always @(posedge clk or posedge rst) begin
    if (rst)
        crc_reg <= 8'b0;
    else if (data_valid)
        crc_reg <= crc_next;
end

endmodule