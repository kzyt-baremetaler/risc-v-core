module MUX4 #(parameter DWIDTH = 32) (
    input wire [DWIDTH-1:0] S1,
    input wire [DWIDTH-1:0] S2,
    input wire [DWIDTH-1:0] S3,
    input wire [DWIDTH-1:0] S4,
    input wire [1:0] C,   
    output wire [DWIDTH-1:0] D);

    function [DWIDTH-1:0] sw;
        input [DWIDTH-1:0] src1;
        input [DWIDTH-1:0] src2;
        input [DWIDTH-1:0] src3;
        input [DWIDTH-1:0] src4;
        input [1:0] sel;
        case (sel)
            2'b00 :  sw = src1;
            2'b01 :  sw = src2;
            2'b10 :  sw = src3;
            2'b11 :  sw = src4;
        endcase
    endfunction
    assign D = sw(S1,S2,S3,S4,C);
endmodule