`define OPCODE_AUCPC  7'b0010111
`define OPCODE_LUI    7'b0110111
`define OPCODE_OP_IMM 7'b0010011
`define OPCODE_LOAD   7'b0000011
`define OPCODE_STORE  7'b0100011

`define FUNCT_ADDI   3'b000
`define FUNCT_SLTI   3'b010
`define FUNCT_SLTIU  3'b011
`define FUNCT_XORI   3'b100
`define FUNCT_ORI    3'b110
`define FUNCT_ANDI   3'b111
`define FUNCT_SLLI   3'b001
`define FUNCT_SRLI   3'b101
`define FUNCT_BYTE  3'b000
`define FUNCT_HALF  3'b001
`define FUNCT_WORD  3'b010
`define FUNCT_UBYTE  3'b100
`define FUNCT_UHALF  3'b101

`define CTRL_WIDTH 17

`define CTRL_LOAD 16
`define CTRL_MA_WIDTH 13
`define CTRL_MA_VALID 12

`define CTRL_MA_WE 11
`define CTRL_AUCPC 10
`define CTRL_ALU 9
`define CTRL_ADD 8

`define CTRL_SLT 7
`define CTRL_AND 6
`define CTRL_OR 5
`define CTRL_XOR 4

`define CTRL_SLL 3
`define CTRL_SRL 2
`define CTRL_SRA 1
`define CTRL_REGW 0

`define CTRL_OP_LUI     {5'b00000,4'b0000,4'b0000,4'b0001}
`define CTRL_OP_AUCPC   {5'b00000,4'b0111,4'b0000,4'b0001}
`define CTRL_OP_ADDI    {5'b00000,4'b0011,4'b0000,4'b0001}
`define CTRL_OP_XORI    {5'b00000,4'b0010,4'b1000,4'b0001}
`define CTRL_OP_ORI     {5'b00000,4'b0010,4'b0100,4'b0001}
`define CTRL_OP_ANDI    {5'b00000,4'b0010,4'b0010,4'b0001}
`define CTRL_OP_SLTI    {5'b00000,4'b0010,4'b0001,4'b0001}
`define CTRL_OP_SLTIU   {5'b00000,4'b0010,4'b0001,4'b0001}
`define CTRL_OP_SLLI    {5'b00000,4'b0010,4'b0000,4'b1001}
`define CTRL_OP_SRLI_A  {5'b00000,4'b0010,4'b0000,4'b0011}
`define CTRL_OP_SRLI_B  {5'b00000,4'b0010,4'b0000,4'b0101}
`define CTRL_OP_LB      {5'b10001,4'b0000,4'b0000,4'b0000}
`define CTRL_OP_LH      {5'b10011,4'b0000,4'b0000,4'b0000}
`define CTRL_OP_LW      {5'b10101,4'b0000,4'b0000,4'b0000}
`define CTRL_OP_LBU     {5'b11001,4'b0000,4'b0000,4'b0000}
`define CTRL_OP_LHU     {5'b11011,4'b0000,4'b0000,4'b0000}
`define CTRL_OP_SB      {5'b10001,4'b1000,4'b0000,4'b0000}
`define CTRL_OP_SH      {5'b10011,4'b1000,4'b0000,4'b0000}
`define CTRL_OP_SW      {5'b10101,4'b1000,4'b0000,4'b0000}
