module CRC8_bit(
    input        clk,
    input        rst,
    input        data_valid,
    input  [7:0] data_in,
    output [7:0] crc_out
);

reg [7:0] crc_reg;
integer i;

assign crc_out = crc_reg;

always @(posedge clk or posedge rst) begin
    if (rst)
        crc_reg <= 8'b0;
    else if (data_valid) begin
        reg [7:0] crc_tmp;
        crc_tmp = crc_reg ^ data_in;
        for (i = 0; i < 8; i = i + 1) begin
            if (crc_tmp[7])
                crc_tmp = (crc_tmp << 1) ^ 8'b00000111;
            else
                crc_tmp = crc_tmp << 1;
        end
        crc_reg <= crc_tmp;
    end
end

endmodule