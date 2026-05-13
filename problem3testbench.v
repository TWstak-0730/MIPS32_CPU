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
PIPELINE_CPU.IM.ins_memory[0] = 32'h3c0fffff;    // nop
PIPELINE_CPU.IM.ins_memory[1] = 32'h001190c0;    // lui $16, 0x0000
PIPELINE_CPU.IM.ins_memory[2] = 32'h31f300ff;    // ori $16, $16, 0x14
PIPELINE_CPU.IM.ins_memory[3] = 32'hae120008;    // lw $8, 0($16)
PIPELINE_CPU.IM.ins_memory[4] = 32'hae130004;    // add $10, $13, $0

PIPELINE_CPU.IM.ins_memory[5] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[6] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[7] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[8] = 32'h00000000;   // nop
PIPELINE_CPU.IM.ins_memory[9] = 32'h00000000;   // nop
	   for(i=0;i<32;i=i+1)
		    PIPELINE_CPU.GPR.gp_registers[i] = 0;
	   // 初始化寄存器值
	   PIPELINE_CPU.GPR.gp_registers[1] = 32'h00000719;
	   PIPELINE_CPU.GPR.gp_registers[2] = 32'hfffffa7c;
	   PIPELINE_CPU.GPR.gp_registers[3] = 32'h00000d33;
	   PIPELINE_CPU.GPR.gp_registers[4] = 32'hfffff699;
	   PIPELINE_CPU.GPR.gp_registers[5] = 32'h00000d70;
	   PIPELINE_CPU.GPR.gp_registers[6] = 32'h00000d74;
	   PIPELINE_CPU.GPR.gp_registers[7] = 32'h00000343;
	   PIPELINE_CPU.GPR.gp_registers[8] = 32'hfffffa5c;
	   PIPELINE_CPU.GPR.gp_registers[9] = 32'h00000d4e;
	   PIPELINE_CPU.GPR.gp_registers[10] = 32'h00000966;
	   PIPELINE_CPU.GPR.gp_registers[11] = 32'hfffffaed;
	   PIPELINE_CPU.GPR.gp_registers[12] = 32'h000003e8;
	   PIPELINE_CPU.GPR.gp_registers[13] = 32'h00000966;
	   PIPELINE_CPU.GPR.gp_registers[14] = 32'h00000005;
	   PIPELINE_CPU.GPR.gp_registers[15] = 32'hffff0000;
	   PIPELINE_CPU.GPR.gp_registers[16] = 32'h00000014;
	   PIPELINE_CPU.GPR.gp_registers[17] = 32'h00000000;
	   PIPELINE_CPU.GPR.gp_registers[18] = 32'h00000000;
	   PIPELINE_CPU.GPR.gp_registers[19] = 32'h00000000;
	   PIPELINE_CPU.GPR.gp_registers[20] = 32'hfffff42c;
	   PIPELINE_CPU.GPR.gp_registers[21] = 32'h00000388;
	   PIPELINE_CPU.GPR.gp_registers[22] = 32'h00000334;
	   PIPELINE_CPU.GPR.gp_registers[23] = 32'hfffffafa;
	   PIPELINE_CPU.GPR.gp_registers[24] = 32'h00460d04;
	   PIPELINE_CPU.GPR.gp_registers[25] = 32'h00000000;
	   PIPELINE_CPU.GPR.gp_registers[26] = 32'hfffffc69;
	   PIPELINE_CPU.GPR.gp_registers[27] = 32'hfffffe67;
	   PIPELINE_CPU.GPR.gp_registers[28] = 32'h00000d51;
	   PIPELINE_CPU.GPR.gp_registers[29] = 32'hfffff4c1;
	   PIPELINE_CPU.GPR.gp_registers[30] = 32'h00000914;
	   PIPELINE_CPU.GPR.gp_registers[31] = 32'hfffff4dc;
	  //产生复位信号
	  RESET = 1;
	  #2 RESET = 0;     
	  #9 RESET = 1;	
   end  
 //还可以根据需要增加打印语句  

endmodule