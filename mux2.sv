module MUX2 #(parameter DWIDTH = 32) (
    input wire [DWIDTH-1:0] A,
    input wire [DWIDTH-1:0] B,
    input wire S,   
    output wire [DWIDTH-1:0] D);
    assign D = S == 1 ? B : A;
endmodule
