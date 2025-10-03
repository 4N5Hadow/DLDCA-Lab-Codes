module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
wire [63:0] States [0:10];
wire [63:0] roundKey [0:10];

assign roundKey[0] = secretKey;

AddRoundKey addkey (
    .currentState (plaintext),
    .roundKey (roundKey[0]),
    .nextState (States[0])
);

genvar i;
generate
    for (i = 0; i < 10; i = i + 1) begin : encrypting
        NextKey k (
            .currentKey(roundKey[i]),
            .nextKey(roundKey[i+1])
        );
        Round r (
            .currentState(States[i]),
            .roundKey(roundKey[i+1]),
            .nextState(States[i+1])
        );
    end
endgenerate

assign ciphertext = States[10];

endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
wire [63:0] sbox_output;
wire [63:0] shifting_output;

genvar i;
generate
    for (i = 0; i < 16; i = i + 1) begin : sboxloop
        SBox subbytes (
            .in (currentState[i*4+3 : i*4]),
            .out (sbox_output[i*4+3 : i*4])
        );
    end
endgenerate

ShiftRows shiftr (
    .currentState (sbox_output),
    .nextState (shifting_output)
);

AddRoundKey addkey (
    .currentState (shifting_output),
    .roundKey (roundKey),
    .nextState (nextState)
);

endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
wire A = in[3];
wire B = in[2];
wire C = in[1];
wire D = in[0];

assign out[3] = ((~C&~D&A&~B)|(~C&D&((~A&~B)|(A&B)))|(~A&B&(C|~D))|(A&C&D));
assign out[2] = ((~A&~C&~D)|(~A&B&~D)|(A&B&~C)|(A&~B&C)|(~B&C&D));
assign out[1] = ((~C&D)|(~B&~C&~D)|(A&~B&~D)|(~A&B&C&~D));
assign out[0] = ((B&~C&~D)|(~A&~C&D)|(A&B&C)|(B&C&~D)|(A&C&~D));

endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);

assign nextKey[63:4] = currentKey[59:0];
assign nextKey[3:0] = currentKey[63:60];

endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);

assign nextState[15:0] = currentState[15:0];
assign nextState[19:16] = currentState[31:28];
assign nextState[31:20] = currentState[27:16];
assign nextState[39:32] = currentState[47:40];
assign nextState[47:40] = currentState[39:32];
assign nextState[59:48] = currentState[63:52];
assign nextState[63:60] = currentState[51:48];

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);

assign nextState = currentState ^ roundKey;

endmodule
