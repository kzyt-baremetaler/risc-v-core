module memory #(parameter ADDR_WIDTH = 14, parameter DATA_WIDTH = 32)(
  input wire clk,
  input wire rst_n,
  input wire [ADDR_WIDTH-1:0] addr,
  input wire [DATA_WIDTH-1:0] din,
  input wire we,
  input wire [3:0] strb,
  input wire valid,
  output reg ready,
  output reg [DATA_WIDTH-1:0] dout
);

  localparam MEM_SIZE = 2**ADDR_WIDTH;
  reg [DATA_WIDTH-1:0] mem [0:MEM_SIZE-1];

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      dout <= 0;
      ready <= 1'b0;
    end else begin
      if (valid) begin
        if (!we) begin
          dout <= mem[addr];
          ready <= 1'b1;
        end else begin
          if (strb[3]) mem[addr][31:24] <= din[31:24];
          if (strb[2]) mem[addr][23:16] <= din[23:16];
          if (strb[1]) mem[addr][15:8]  <= din[15:8];
          if (strb[0]) mem[addr][7:0]   <= din[7:0];
          ready <= 1'b1;
        end
      end else begin
        ready <= 1'b0;
      end
    end
  end
endmodule

module memory_access #(parameter ADDR_WIDTH = 14, parameter DATA_WIDTH = 32)(
  input wire clk,
  input wire rst_n,
  input wire [4:0] ctrl, // [4:2]width, [1]valid, [0]we
  input wire [ADDR_WIDTH-1:0] addr,
  input wire [DATA_WIDTH-1:0] din,
  output wire [DATA_WIDTH-1:0] dout, // outputをwireに変更
  output wire ready                  // readyを追加
);

  // --- 信号の分離 ---
  wire [2:0] width = ctrl[4:2];
  wire valid = ctrl[1];
  wire we    = ctrl[0];
  wire [1:0] addr_lsb = addr[1:0];

  // --- ストローブ信号の生成ロジック ---
  logic [3:0] strb_gen;
  always_comb begin
    strb_gen = 4'b0000;
    if (we) begin
      case (width)
        3'b000: strb_gen = (4'b0001 << addr_lsb); // SB
        3'b001: strb_gen = (addr_lsb[1]) ? 4'b1100 : 4'b0011; // SH
        3'b010: strb_gen = 4'b1111; // SW
        default: strb_gen = 4'b0000;
      endcase
    end
  end

  // --- Function: Data alignment for Write ---
  function automatic [DATA_WIDTH-1:0] f_data_in(
    input [DATA_WIDTH-1:0] d_in,
    input [2:0] w,
    input [1:0] a
  );
    case (w)
      3'b000: f_data_in = {4{d_in[7:0]}};  // Byte: 各位置にコピー
      3'b001: f_data_in = {2{d_in[15:0]}}; // Half: 前後にコピー
      default: f_data_in = d_in;           // Word
    endcase
  endfunction

  // --- Function: Data alignment for Read ---
  function automatic [DATA_WIDTH-1:0] f_data_out(
    input [DATA_WIDTH-1:0] d_out,
    input [2:0] w,
    input [1:0] a
  );
    logic [31:0] shifted;
    shifted = d_out >> (a * 8);
    case (w)
      3'b000: f_data_out = {{24{shifted[7]}},  shifted[7:0]};  // LB
      3'b001: f_data_out = {{16{shifted[15]}}, shifted[15:0]}; // LH
      3'b010: f_data_out = shifted;                            // LW
      3'b100: f_data_out = {24'd0, shifted[7:0]};              // LBU
      3'b101: f_data_out = {16'd0, shifted[15:0]};             // LHU
      default: f_data_out = shifted;
    endcase
  endfunction

  wire [DATA_WIDTH-1:0] mem_in_w = f_data_in(din, width, addr_lsb);
  wire [DATA_WIDTH-1:0] mem_out_w;

  memory #(.ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(32)) u_mem (
    .clk(clk),
    .rst_n(rst_n),
    .addr(addr),
    .din(mem_in_w),
    .we(we),
    .strb(strb_gen),
    .valid(valid),
    .ready(ready),
    .dout(mem_out_w)
  );

  assign dout = f_data_out(mem_out_w, width, addr_lsb);

endmodule