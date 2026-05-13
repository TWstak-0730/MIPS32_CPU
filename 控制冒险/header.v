//aluop 
`define ADD       4'b0000 
`define SUB       4'b0001
`define AND       4'b0010
`define OR        4'b0011
`define SLT       4'b0100
`define LUI       4'b0101
`define BGEZ_BLTZ 4'b0110
`define BGTZ_BLEZ 4'b0111
`define SLL       4'b1000 
`define SRA       4'b1001
`define SRL       4'b1010
`define SLTU      4'b1011
`define XOR       4'b1100
`define MULT      4'b1101
`define DIV       4'b1110
 
//funct (when op=0)   add, sll, mult, div, mflo, slt
`define FUNCT_ADDU 6'b100001
`define FUNCT_SUBU 6'b100011
`define FUNCT_ADD  6'b100000       //add
`define FUNCT_AND  6'b100100
`define FUNCT_OR   6'b100101
`define FUNCT_SLT  6'b101010       //slt
`define FUNCT_JR   6'b001000
`define FUNCT_SLL    6'b000000     //sll
`define FUNCT_SLLV   6'b000100
`define FUNCT_SRA    6'b000011
`define FUNCT_SRAV   6'b000111
`define FUNCT_SRL    6'b000010
`define FUNCT_SRLV   6'b000110
`define FUNCT_SLTU   6'b101011
`define FUNCT_JALR   6'b001001
`define FUNCT_XOR    6'b100110
`define FUNCT_MULT   6'b011000           //mult
`define FUNCT_DIV    6'b011010           //div
`define FUNCT_MFLO   6'b010010           //mflo
`define FUNCT_MFHI   6'b010000           //mfhi


//op    
`define OP_R       6'b000000

`define OP_ADDI    6'b001000
`define OP_ADDIU   6'b001001
`define OP_ANDI    6'b001100
`define OP_ORI     6'b001101
`define OP_LUI     6'b001111

`define OP_LW      6'b100011
`define OP_SW      6'b101011

`define OP_BEQ     6'b000100
`define OP_JAL     6'b000011
`define OP_J       6'b000010

`define OP_BNE     6'b000101     //不等于
//bgez和gltz的op字段相同，通过rt字段区分两条指令
`define OP_BGEZ    6'b000001     //>=
`define OP_BLTZ    6'b000001     //<

`define OP_BGTZ    6'b000111     //>
`define OP_BLEZ    6'b000110     //<=      

`define OP_LB      6'b100000     //加载字节（有符号）
`define OP_LBU     6'b100100     //加载字节（无符号）
`define OP_LH      6'b100001     //加载半字（有符号）
`define OP_LHU     6'b100101     //加载半字（无符号）
`define OP_SB      6'b101000     //存储字节
`define OP_SH      6'b101001     //存储半字

`define OP_SLTI    6'b001010     //小于立即数置1 （有符号）
`define OP_SLTIU   6'b001011     //小于立即数置1（无符号）

`define OP_XORI    6'b001110

//s_ext
`define S_ZERO  1'b0
`define S_SIGN  1'b1

//s_npc
`define NORMAL_ADDR  2'b00
`define BRANCH_ADDR  2'b01
`define ABS_ADDR     2'b10
`define REG_ADDR     2'b11

//s_gpr_data_write
`define S_PC4      2'b00
`define S_C        2'b01
`define S_DATAOUT  2'b10
`define S_HILO     2'b11

//s_gpr_num_write
`define S_RD       2'b00
`define S_RT       2'b01
`define S_31       2'b10

//s_field
`define S_WORD      2'b00
`define S_BYTE      2'b01
`define S_HALFWORD  2'b10

//s_sign
`define S_S   1'b1
`define S_U   1'b0

//s_hi_lo
`define S_LO   1'b0
`define S_HI   1'b1


