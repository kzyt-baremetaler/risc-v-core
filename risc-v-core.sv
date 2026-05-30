`include "rv32i_opcode.sv"
`include "mux2.sv"
`include "mux4.sv"
`include "latch.sv"
`include "programcounter.sv"

module add4(
    input wire [31:0] pc,
    output wire [31:0] next_pc);

    assign next_pc = pc + 4;
endmodule

module instmem(addr, data);
    parameter AWIDTH=8,DWIDTH=32,WORDS=256;
    input wire [AWIDTH-1:0] addr;
    output wire [DWIDTH-1:0] data;

    reg [DWIDTH-1:0] mem [WORDS];

    assign data = mem[addr/4];

    integer i;
    initial begin
        mem[0] = 32'h12300093; // {12'h123, 5'0, 3'b000, 5'1, 7'h13};  //ADDI r1, r0, 0x123 => r1 = 0x123     
    //      mem[1] = 32'h00000013; // {12'h000, 5'0, 3'b000, 5'0, 7'h13};  //ADDI r0, r0, 0 => NOP
        mem[1] = 32'h12308113; // {12'h123, 5'1, 3'b000, 5'2, 7'h13};  //ADDI r2, r1, 0x123 => r2 = 0x246
        mem[2] = 32'h5550F193; // {12'h555, 5'1, 3'b111, 5'3, 7'h13};  //ANDI r3, r1, 0x555 => r3 = 0x101
        mem[3] = 32'hAAA0F213; // {12'hAAA, 5'1, 3'b111, 5'4, 7'h13};  //ANDI r4, r1, 0xAAA => r4 = 0x022
        mem[4] = 32'h5550E293; // {12'h555, 5'1, 3'b110, 5'5, 7'h13};  //ORI  r5, r1, 0x555 => r5 = 0x577
        mem[5] = 32'h5550C313; // {12'h555, 5'1, 3'b100, 5'6, 7'h13};  //XORI r6, r1, 0x555 => r6 = 0x476
        mem[6] = 32'h00000013;
        mem[7] = 32'h00000013;
        mem[8] = 32'h00000013;
        mem[9] = 32'h00000013;
        mem[10] = 32'h00000013;
    end

endmodule

module decoder(
    input wire [31:0] inst,
    input wire clk,
    input wire rst_n,
    output reg [4:0] rdst,
    output reg [31:0] imm,
    output reg [`CTRL_WIDTH-1:0] ctrl);

    wire [6:0] opcode;
    function [`CTRL_WIDTH-1:0] dec;
        input [6:0] opcode;
        input [2:0] funct;
        input inst30;
        begin
            case (opcode)
                `OPCODE_LUI     : dec = `CTRL_OP_LUI;
                `OPCODE_AUCPC   : dec = `CTRL_OP_AUCPC;
                `OPCODE_OP_IMM  : begin
                case (funct)
                    `FUNCT_ADDI  : dec = `CTRL_OP_ADDI;
                    `FUNCT_XORI  : dec = `CTRL_OP_XORI;
                    `FUNCT_ORI   : dec = `CTRL_OP_ORI;
                    `FUNCT_ANDI  : dec = `CTRL_OP_ANDI;
                    `FUNCT_SLTI  : dec = `CTRL_OP_SLTI;
                    `FUNCT_SLTIU : dec = `CTRL_OP_SLTIU;
                    `FUNCT_SLLI  : dec = `CTRL_OP_SLLI;
                    `FUNCT_SRLI  : dec = inst30 == 1 ? `CTRL_OP_SRLI_A : `CTRL_OP_SRLI_B;
                endcase
                end
                `OPCODE_LOAD     : begin
                    case (funct)
                    `FUNCT_BYTE     : dec = `CTRL_OP_LB;
                    `FUNCT_HALF     : dec = `CTRL_OP_LH;
                    `FUNCT_WORD     : dec = `CTRL_OP_LW;
                    `FUNCT_UBYTE     : dec = `CTRL_OP_LBU;
                    `FUNCT_UHALF     : dec = `CTRL_OP_LHU;
                    endcase
                end
                default        : dec = 18'b000000000000000000;
            endcase
        end
    endfunction

    function [31:0] immidiate;
        input [31:0] inst;
        begin
            case (inst[6:0])
                `OPCODE_LUI    : immidiate = {inst[31:12], 12'b000000000000};
                `OPCODE_AUCPC  : immidiate = {inst[31:12], 12'b000000000000};
                `OPCODE_OP_IMM : 
                case (inst[14:12])
                    `FUNCT_SLTIU  : immidiate = {20'b0, inst[31:20]};
                    default        : immidiate = {20'(inst[31]),inst[31:20]};
                endcase
            endcase
        end
    endfunction
    always @(posedge clk) begin
        imm <= #1 immidiate(inst);
        ctrl <= #1 dec(inst[6:0], inst[14:12], inst[30]);
        rdst <= #1 inst[11:7];
    end
    initial begin
        ctrl = `CTRL_WIDTH'b0;
    end
endmodule

module regfile(
    input wire [4:0] rd_reg1,
    input wire [4:0] rd_reg2,
    input wire [4:0] wt_reg,
    input wire [31:0] wt_data,
    input wire wt,
    input wire clk,
    input wire rst_n,
    output reg [31:0] rd_data1,
    output reg [31:0] rd_data2);
    reg [31:0] reg_data[4:0];
    integer i;

    always @(posedge clk) begin
        if (rst_n == 0)
            for (i=1;i<32;i++)
                reg_data[i] <= 32'h00000000;
        else if (wt == 1)
            if (wt_reg == 0)
                reg_data[0] <= 0;
            else
                reg_data[wt_reg] <= wt_data;
        if (rst_n == 0)
            rd_data1 <= 32'h00000000;
        else
            rd_data1 <= reg_data[rd_reg1];
        if (rst_n == 0)
            rd_data2 <= 32'h00000000;
        else
            rd_data2 <= reg_data[rd_reg2];
    end
    initial begin
        for (i=0;i<32;i++)
            reg_data[i] = 0;
    end
    
endmodule

module RAWHazardChecker(rsrc1, rsrc2, s3_rdst, s4_rdst, s5_rdst,clk, rst_n, raw_hzd1, raw_hzd2);
    input wire [4:0] rsrc1;
    input wire [4:0] rsrc2;
    input wire [4:0] s3_rdst;
    input wire [4:0] s4_rdst;
    input wire [4:0] s5_rdst;
    input wire clk;
    input wire rst_n;
    output reg [0:1] raw_hzd1;
    output reg [0:1] raw_hzd2;

    initial begin
        raw_hzd1 = 2'b00;
        raw_hzd2 = 2'b00;
    end

    always @(posedge clk) begin
        if (rst_n == 0)
            raw_hzd1 <= 2'b00;
        else if (rsrc1 == s3_rdst)
            raw_hzd1 <= 2'b01;
        else if (rsrc1 == s4_rdst)
            raw_hzd1 <= 2'b10;
        else if (rsrc1 == s5_rdst)
            raw_hzd1 <= 2'b11;
        else
            raw_hzd1 <= 2'b00;
            
        if (rst_n == 0)
            raw_hzd2 <= 2'b00;
        else if (rsrc1 == s3_rdst)
            raw_hzd2 <= 2'b01;
        else if (rsrc2 == s4_rdst)
            raw_hzd2 <= 2'b10;
        else if (rsrc2 == s5_rdst)
            raw_hzd2 <= 2'b11;
        else
            raw_hzd2 <= 2'b00;
    end

endmodule

/*
ctrl = {add,and,or,xor,slt,sll,srl,sra}
*/
module alu(s1,s2,ctrl,d);
    input wire [31:0] s1;
    input wire [31:0] s2;
    input wire [7:0] ctrl;
    output wire [31:0] d;

    function [31:0] exec; 
        input [4:0] ctrl;
        input [31:0] s1;
        input [31:0] s2;
        if (ctrl[`CTRL_ADD])
            exec = s1 + s2;
        else if (ctrl[`CTRL_AND] == 1)
            exec = s1 & s2;
        else if (ctrl[`CTRL_OR] == 1)
            exec = s1 | s2;
        else if (ctrl[`CTRL_XOR] == 1)
            exec = s1 ^ s2;
        else if (ctrl[`CTRL_SLT] == 1)
            if (s1 < s2)
                exec = 1;
            else
                exec = 0;
        else if (ctrl[`CTRL_SLL] == 1)
            exec = s1 << s2;
        else if (ctrl[`CTRL_SRL] == 1)
            exec = s1 >> s2;
        else if (ctrl[`CTRL_SRA] == 1)
            exec = s1 >>> s2;
    endfunction
    assign d = exec(ctrl, s1, s2);
endmodule

module risc_v(
    input wire clk,
    input wire rst_n);

    // Fetch Stage
    wire [31:0] s1_pc;
    wire [31:0] s1_inst;
    wire [4:0] s1_rsrc1 = s1_inst[19:15];
    wire [4:0] s1_rsrc2 = s1_inst[24:20];

    ProgramCounter ProgramCounter(clk,rst_n, s1_pc);
    instmem instmem(.addr(s1_pc[7:0]),.data(s1_inst));

    // Decorde Stage
    wire [31:0] s2_pc;
    wire [4:0] s2_rdst;
    wire [31:0] s2_imm;
    wire [`CTRL_WIDTH-1:0] s2_ctrl;
    wire [31:0] s2_rd_data1;
    wire [31:0] s2_rd_data2;
    wire [31:0] s2_fw_data1;
    wire [31:0] s2_fw_data2;
    wire [1:0] raw_hzd1;
    wire [1:0] raw_hzd2;

    LATCH L2(.I(s1_pc), .clk(clk), .O(s2_pc));
    decoder decoder(
        .inst(s1_inst),
        .clk(clk),
        .rst_n(rst_n),
        .rdst(s2_rdst),
        .imm(s2_imm),
        .ctrl(s2_ctrl));

    regfile regfile(
        .rd_reg1(s1_rsrc1),
        .rd_reg2(s1_rsrc2),
        .wt_reg(s5_rdst),
        .wt_data(s5_dst),
        .wt(s5_ctrl[`CTRL_REGW]),
        .clk(clk),
        .rst_n(rst_n),
        .rd_data1(s2_rd_data1),
        .rd_data2(s2_rd_data2));

    RAWHazardChecker RAWHazardChecker(
        .rsrc1(s1_rsrc1),
        .rsrc2(s1_rsrc2),
        .s3_rdst(s2_rdst),
        .s4_rdst(s3_rdst),
        .s5_rdst(s4_rdst),
        .clk(clk),
        .rst_n(rst_n),
        .raw_hzd1(raw_hzd1),
        .raw_hzd2(raw_hzd2));
    
    MUX4 MUX4_1(
        .S1(s2_rd_data1),
        .S2(s3_dst),
        .S3(s4_dst),
        .S4(s5_dst),
        .C(raw_hzd1),
        .D(s2_fw_data1));
    MUX4 MUX4_2(
        .S1(s2_rd_data2),
        .S2(s3_dst),
        .S3(s4_dst),
        .S4(s5_dst),
        .C(raw_hzd1),
        .D(s2_fw_data2));

    // Execute Stage
    wire [4:0] s3_rdst;
    wire [31:0] s3_imm;
    wire [`CTRL_WIDTH-1:0] s3_ctrl;
    wire [31:0] s3_aludst;
    wire [31:0] s3_pc;
    wire [31:0] s3_dst;
    wire [31:0] s3_rd_data1;
    wire [31:0] s3_src1;

    LATCH #(.DWIDTH(5)) L4(.I(s2_rdst),.clk(clk),.O(s3_rdst));
    LATCH L6(.I(s2_imm),.clk(clk),.O(s3_imm));
    LATCH #(.DWIDTH(`CTRL_WIDTH)) L7(.I(s2_ctrl),.clk(clk),.O(s3_ctrl));
    LATCH L5(.I(s2_pc),.clk(clk),.O(s3_pc));
    LATCH L11(.I(s2_fw_data1),.clk(clk),.O(s3_rd_data1));

    MUX2 REGorPC(.A(s3_rd_data1),.B(s3_pc),.S(s3_ctrl[`CTRL_AUCPC]),.D(s3_src1));
    alu alu(.s1(s3_src1), .s2(s3_imm), .ctrl(s3_ctrl[8:1]), .d(s3_aludst));
    MUX2 IMMorALU(.A(s3_imm),.B(s3_aludst),.S(s3_ctrl[`CTRL_ALU]),.D(s3_dst));

    // MemoryAccess State
    wire [4:0] s4_rdst;
    wire [31:0] s4_dst;
    wire [`CTRL_WIDTH-1:0] s4_ctrl;

    LATCH #(.DWIDTH(5)) L8 (.I(s3_rdst),.clk(clk),.O(s4_rdst));
    LATCH L9(.I(s3_dst),.clk(clk),.O(s4_dst));
    LATCH #(.DWIDTH(`CTRL_WIDTH)) L10 (.I(s3_ctrl),.clk(clk),.O(s4_ctrl));


    // Write back State
    wire [4:0] s5_rdst;
    wire [31:0] s5_dst;
    wire [`CTRL_WIDTH-1:0] s5_ctrl;

    LATCH #(.DWIDTH(5)) L12 (.I(s4_rdst),.clk(clk),.O(s5_rdst));
    LATCH L13(.I(s4_dst),.clk(clk),.O(s5_dst));
    LATCH #(.DWIDTH(`CTRL_WIDTH)) L14 (.I(s4_ctrl),.clk(clk),.O(s5_ctrl));

endmodule