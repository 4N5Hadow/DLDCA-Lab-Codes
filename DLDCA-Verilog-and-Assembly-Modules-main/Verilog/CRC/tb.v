module CRC8_tb;
    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg data_valid;
    wire [7:0] crc_out;

    CRC8_bit dut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .crc_out(crc_out)
    );

    initial clk = 0;
    always #5 clk = ~clk; // 10ns clock

    initial begin
        rst = 1; data_valid = 0; data_in = 0;
        #10;
        rst = 0;

        data_in = 8'hAB; data_valid = 1; #10;
        data_in = 8'hCD; data_valid = 1; #10;
        data_in = 8'hEF; data_valid = 1; #10;

        data_valid = 0;
        #20;

        $finish;
    end
endmodule