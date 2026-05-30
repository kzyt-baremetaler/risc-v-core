`timescale 1ns / 1ps
`include "memory.sv"

module testbench;
  reg clk;
  reg rst_n;
  reg [4:0] addr;
  reg [31:0] din;
  reg we, valid;
  reg [3:0] strb;
  wire ready;
  wire [31:0] dout;

  memory #(.ADDR_WIDTH(5), .DATA_WIDTH(32)) mem (
    .clk(clk),
    .rst_n(rst_n),
    .addr(addr),
    .din(din),
    .we(we),
    .strb(strb),
    .valid(valid),
    .ready(ready),
    .dout(dout)
  );

initial begin
    $dumpfile("tb_memory.vcd");
    $dumpvars(0, testbench);
end

  initial begin
    // 初期化
    clk = 0;
    rst_n = 0;
    addr = 0;
    din = 0;
    we = 0;
    valid = 0;

    // クロックの生成
    forever #5 clk = ~clk;
  end

  initial begin
    // テストシナリオ
    @(posedge clk);
    rst_n = 1; // リセット解除

    @(posedge clk);
    addr = 16'd0;
    din = 32'h87650001;
    we = 1;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd1;
    din = 32'h87650002;
    we = 1;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd2;
    din = 32'h87650003;
    we = 1;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd3;
    din = 32'h87650004;
    we = 1;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd0;
    we = 0;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd1;
    we = 0;
    valid = 1;
    strb = 4'b1111;
    #10;

    @(posedge clk);
    addr = 16'd2;
    we = 0;
    valid = 1;
    strb = 4'b1111;
    #10;

    rst_n = 0; // リセット
    $finish(2);
  end

endmodule
