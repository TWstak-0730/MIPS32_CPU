module forward_ctrl(
    output reg [1:0] s_forward_a,       // EXE级操作数A的前向选择
    output reg [1:0] s_forward_b,       // EXE级操作数B的前向选择 
    output reg [1:0] s_forward_hilo,    // HILO寄存器前向选择
    input reg_write_mem,                // MEM级寄存器写使能
    input reg_write_wb,                 // WB级寄存器写使能
    input [4:0] num_write_mem,          // MEM级写寄存器号
    input [4:0] num_write_wb,           // WB级写寄存器号
    input [4:0] rs,                     // EXE级rs寄存器号
    input [4:0] rt,                     // EXE级rt寄存器号
    input hilo_write_mem,               // MEM级HILO写使能
    input hilo_write_wb,                // WB级HILO写使能
    input s_hi_lo                      // 选择HI/LO寄存器
);

// 判断条件
wire cond_rs_mem = (rs != 0) && reg_write_mem && (rs == num_write_mem);  // EXE级rs是MEM级目的寄存器
wire cond_rs_wb = (rs != 0) && reg_write_wb && (rs == num_write_wb);     // EXE级rs是WB级目的寄存器

wire cond_rt_mem = (rt != 0) && reg_write_mem && (rt == num_write_mem);  // EXE级rt是MEM级目的寄存器  
wire cond_rt_wb = (rt != 0) && reg_write_wb && (rt == num_write_wb);     // EXE级rt是WB级目的寄存器

wire cond_hilo_mem = hilo_write_mem;    // MEM级写HILO
wire cond_hilo_wb = hilo_write_wb;      // WB级写HILO

// 前向选择逻辑
always @(*) begin
    // 操作数A的前向选择
    if(cond_rs_mem)        // MEM级前向优先
        s_forward_a = 2'b10;
    else if(cond_rs_wb)    // WB级前向次之
        s_forward_a = 2'b01;
    else                   // 无需前向
        s_forward_a = 2'b00;
        
    // 操作数B的前向选择  
    if(cond_rt_mem)
        s_forward_b = 2'b10;
    else if(cond_rt_wb)
        s_forward_b = 2'b01;
    else
        s_forward_b = 2'b00;
        
    // HILO寄存器前向选择
    if(cond_hilo_mem)
        s_forward_hilo = s_hi_lo ? 2'b10 : 2'b01;  // 根据s_hi_lo选择HI或LO
    else if(cond_hilo_wb)
        s_forward_hilo = s_hi_lo ? 2'b11 : 2'b10;
    else
        s_forward_hilo = 2'b00;
end

endmodule