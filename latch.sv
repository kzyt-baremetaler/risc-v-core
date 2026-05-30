module LATCH #(
    parameter DWIDTH = 32)(
    input wire [DWIDTH-1:0] I,
    input wire clk,
    output reg [DWIDTH-1:0] O);

    always @(posedge clk) begin
        O <= #1 I;
    end
    initial begin
        O <= #1 0;
    end
endmodule