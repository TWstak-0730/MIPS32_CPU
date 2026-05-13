`timescale 10ns / 1ns
module s_cycle_cpu_test;

reg CLOCK, RESET;
//实例化
pipeline_cpu PIPELINE_CPU( .clock(CLOCK),
                 .reset(RESET) );
//产生clock
initial
begin
	CLOCK = 0;
	forever #5 CLOCK = ~CLOCK;
end

integer i;
	
initial
   begin
// 加载指令序列
PIPELINE_CPU.IM.ins_memory[0] = 32'h00000000;    // nop
PIPELINE_CPU.IM.ins_memory[1] = 32'h3c100000;    // lui $16, 0x0000
PIPELINE_CPU.IM.ins_memory[2] = 32'h36100014;    // ori $16, $16, 0x14
PIPELINE_CPU.IM.ins_memory[3] = 32'h8e080000;    // lw $8, 0($16)
PIPELINE_CPU.IM.ins_memory[4] = 32'h01a05020;    // add $10, $13, $0
PIPELINE_CPU.IM.ins_memory[5] = 32'h01004820;    // add $9, $8, $0
PIPELINE_CPU.IM.ins_memory[6] = 32'h014c4820;    // add $9, $10, $12
PIPELINE_CPU.IM.ins_memory[7] = 32'h2120000a;    // addi $0, $9, 10
PIPELINE_CPU.IM.ins_memory[8] = 32'h34a60014;    // ori $6, $5, 0x14
PIPELINE_CPU.IM.ins_memory[9] = 32'h200e0005;    // addi $14, $0, 5
PIPELINE_CPU.IM.ins_memory[10] = 32'h00cf0018;   // mult $6, $15
PIPELINE_CPU.IM.ins_memory[11] = 32'h21cf000a;   // addi $15, $14, 10
PIPELINE_CPU.IM.ins_memory[12] = 32'h0000c012;   // mflo $24
PIPELINE_CPU.IM.ins_memory[13] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[14] = 32'h0309c82a;   // slt $25, $24, $9
PIPELINE_CPU.IM.ins_memory[15] = 32'h0085001a;   // div $4, $5
PIPELINE_CPU.IM.ins_memory[16] = 32'h01ca7820;   // add $15, $14, $10
PIPELINE_CPU.IM.ins_memory[17] = 32'h00008812;   // mflo $17
PIPELINE_CPU.IM.ins_memory[18] = 32'h3c0fffff;   // lui $14, 0xffff
PIPELINE_CPU.IM.ins_memory[19] = 32'h001190c0;   // sll $18, $17, 3
PIPELINE_CPU.IM.ins_memory[20] = 32'h31f300ff;   // andi $19, $15, 0xff
PIPELINE_CPU.IM.ins_memory[21] = 32'hae120008;   // sw $18, 8($16)
PIPELINE_CPU.IM.ins_memory[22] = 32'hae130004;   // sw $19, 4($16)
PIPELINE_CPU.IM.ins_memory[23] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[24] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[25] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[26] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[27] = 32'h00000000;   // nop
	   for(i=0;i<32;i=i+1)
		    PIPELINE_CPU.GPR.gp_registers[i] = 0;
	   // 初始化寄存器值
	   PIPELINE_CPU.GPR.gp_registers[1] = 32'h000001c5;
	   PIPELINE_CPU.GPR.gp_registers[2] = 32'hfffff4a8;
	   PIPELINE_CPU.GPR.gp_registers[3] = 32'hfffffe32;
	   PIPELINE_CPU.GPR.gp_registers[4] = 32'h000005ed;
	   PIPELINE_CPU.GPR.gp_registers[5] = 32'h00000198;
	   PIPELINE_CPU.GPR.gp_registers[6] = 32'h000003bc;
	   PIPELINE_CPU.GPR.gp_registers[7] = 32'hfffffc32;
	   PIPELINE_CPU.GPR.gp_registers[8] = 32'h00000564;
	   PIPELINE_CPU.GPR.gp_registers[9] = 32'h00000b5d;
	   PIPELINE_CPU.GPR.gp_registers[10] = 32'h00000d9e;
	   PIPELINE_CPU.GPR.gp_registers[11] = 32'h00000b5d;
	   PIPELINE_CPU.GPR.gp_registers[12] = 32'hfffff62d;
	  //产生复位信号
	  RESET = 1;
	  #2 RESET = 0;     
	  #9 RESET = 1;	
   end  
 //还可以根据需要增加打印语句  

endmodule