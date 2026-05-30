`timescale 1ns / 1ns
`include "risc-v-core.sv"

module tb_riscv;
reg clk;
reg rst_n;

risc_v risc_v
(
    .clk (clk),
    .rst_n (rst_n)
);

localparam CLK_PERIOD = 10;

initial begin
    $dumpfile("tb_riscv.vcd");
    $dumpvars(0, tb_riscv);
end

initial begin
    clk = 0;
    rst_n = 0;
    repeat(2) @(posedge clk);
    rst_n<=1;
    @(posedge clk);
    repeat(12) @(posedge clk);
    $finish(2);
end

always #(CLK_PERIOD/2) clk=~clk;

endmodule
`default_nettype wire