`timescale 10ns / 1ns

module extracted_test;

reg CLOCK, RESET;

// 实例化流水线CPU
pipeline_cpu PIPELINE_CPU( .clock(CLOCK),
                           .reset(RESET) );

// 产生时钟信号
initial begin
    CLOCK = 0;
    forever #5 CLOCK = ~CLOCK;
end

integer i;
integer cycle_count;

initial begin
    // 初始化周期计数器
    cycle_count = 0;
    
    // 根据运行结果提取的指令序列
    PIPELINE_CPU.IM.ins_memory[0] = 32'h00000000;    // nop
    PIPELINE_CPU.IM.ins_memory[1] = 32'h00000000;    // nop  
    PIPELINE_CPU.IM.ins_memory[2] = 32'h3c100000;    // lui $16, 0x0000
    PIPELINE_CPU.IM.ins_memory[3] = 32'h36100010;    // ori $16, $16, 0x0010
    PIPELINE_CPU.IM.ins_memory[4] = 32'h8e080000;    // lw $8, 0($16)
    PIPELINE_CPU.IM.ins_memory[5] = 32'h01004820;    // add $9, $8, $0
    PIPELINE_CPU.IM.ins_memory[6] = 32'h00000000;    // nop
    PIPELINE_CPU.IM.ins_memory[7] = 32'h0c000c11;    // jal 0x3044
    PIPELINE_CPU.IM.ins_memory[8] = 32'h01ac5020;    // add $10, $13, $12
    PIPELINE_CPU.IM.ins_memory[9] = 32'h11600012;    // beq $11, $0, 0x48 (相对跳转)
    PIPELINE_CPU.IM.ins_memory[10] = 32'h21a00005;   // addi $13, $13, 5
    PIPELINE_CPU.IM.ins_memory[11] = 32'h200d000a;   // addi $13, $0, 10
    PIPELINE_CPU.IM.ins_memory[12] = 32'h01cf0018;   // mult $14, $15
    PIPELINE_CPU.IM.ins_memory[13] = 32'h0000c012;   // mflo $24
    PIPELINE_CPU.IM.ins_memory[14] = 32'h200b0000;   // addi $11, $0, 0
    PIPELINE_CPU.IM.ins_memory[15] = 32'h00000000;   // nop
    PIPELINE_CPU.IM.ins_memory[16] = 32'h08000c08;   // j 0x3020
    PIPELINE_CPU.IM.ins_memory[17] = 32'h0109c82a;   // slt $25, $8, $9  
    PIPELINE_CPU.IM.ins_memory[18] = 32'h15090008;   // bne $8, $9, 0x20 (相对跳转)
    PIPELINE_CPU.IM.ins_memory[19] = 32'h0109001a;   // div $8, $9
    PIPELINE_CPU.IM.ins_memory[20] = 32'h00008812;   // mflo $17
    PIPELINE_CPU.IM.ins_memory[21] = 32'h001190c0;   // sll $18, $17, 3
    PIPELINE_CPU.IM.ins_memory[22] = 32'h02204020;   // add $8, $17, $0
    PIPELINE_CPU.IM.ins_memory[23] = 32'h325300ff;   // andi $19, $18, 0xff
    PIPELINE_CPU.IM.ins_memory[24] = 32'hae130004;   // sw $19, 4($16)
    PIPELINE_CPU.IM.ins_memory[25] = 32'h00000000;   // nop
    PIPELINE_CPU.IM.ins_memory[26] = 32'h08000c11;   // j 0x3044
    PIPELINE_CPU.IM.ins_memory[27] = 32'h03e00008;   // jr $31
    PIPELINE_CPU.IM.ins_memory[28] = 32'h00000000;   // nop
    PIPELINE_CPU.IM.ins_memory[29] = 32'h00000000;   // nop
    PIPELINE_CPU.IM.ins_memory[30] = 32'h00000000;   // nop
    PIPELINE_CPU.IM.ins_memory[31] = 32'h00000000;   // nop
    
    // 清零所有寄存器
    for(i=0; i<32; i=i+1)
        PIPELINE_CPU.GPR.gp_registers[i] = 0;
        
    // 初始化测试数据寄存器 (根据运行结果推测的初始值)
    PIPELINE_CPU.GPR.gp_registers[11] = 32'h0000079f;   // $11
    PIPELINE_CPU.GPR.gp_registers[12] = 32'h00000106;   // $12  
    PIPELINE_CPU.GPR.gp_registers[14] = 32'h00000f94;   // $14
    PIPELINE_CPU.GPR.gp_registers[15] = 32'hfffff432;   // $15
    
    // 初始化数据存储器
    PIPELINE_CPU.DM.data_memory[4] = 32'hfffffca4;      // 地址0x10处的数据
     // 产生复位信号
    RESET = 1;
    #2 RESET = 0;     
    #9 RESET = 1;
end

endmodule