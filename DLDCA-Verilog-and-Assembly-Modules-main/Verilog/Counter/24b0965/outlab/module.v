module getNextState (
    input [2:0] currentState,
    output [2:0] nextState
);

assign nextState[2] = (currentState[1]&currentState[0])^currentState[2];
assign nextState[1] = (currentState[0])^currentState[1];
assign nextState[0] = ~currentState[0];
    
endmodule

module threeBitCounter (
    input clk,
    input reset,
    output reg [2:0] count  
);

wire [2:0] next;
getNextState gettingNextState (
    .currentState(count),
    .nextState(next)
);

always @(posedge clk or posedge reset) 
begin
    if (reset) 
    begin
        count <= 3'b000;
    end
    else 
    begin
        count <= next;
    end
end

endmodule

module counterToLights (
    input [2:0] count,
    output [2:0] rgb
);

assign rgb[0] = (~count[2] | count[1]) ^ count[0];
assign rgb[1] = ~((count[2] | count[1]) & (count[0] | count[1]) & (count[2] | count[0]));
assign rgb[2] = (count[2] | ~count[0]) ^ count[1];

endmodule

module rgbLighter (
    input clk,
    input reset,
    output reg [2:0] rgb
);

wire [2:0] count_w;
wire [2:0] rgb_w;

threeBitCounter counter (
    .clk(clk),
    .reset(reset),
    .count(count_w)
);
counterToLights lights (
    .count(count_w),
    .rgb(rgb_w)
);
always @(posedge clk or posedge reset)
begin
    if (reset) 
    begin
        rgb <= 3'b000;
    end
    else 
    begin
        rgb <= rgb_w;
    end
end

endmodule
