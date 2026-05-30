
module ProgramCounter(clk, rst_n, pc);
    parameter AWIDTH = 32;
    input wire clk;
    input wire rst_n;
    output reg [AWIDTH-1:0] pc;

    wire [AWIDTH-1:0] next_pc;

    assign next_pc = pc + 4;

    always @(posedge clk) begin
        if (rst_n == 0)
            pc <= #1 0;
        else
            pc <= #1 next_pc;
    end

    initial begin
        pc <= #1 0;
    end
endmodule