module hazard_detect(
    output reg stall,                    // 阻塞信号
    input [4:0] rs_ex,                   // ID级rs寄存器号
    input [4:0] rt_ex,                   // ID级rt寄存器号
    input [4:0] rt_mem,                   // EX级rt寄存器号（lw指令的目标寄存器）
    input [1:0] s_gpr_data_write_mem,     // EX级寄存器写数据选择
    input reg_write_mem,                  // EX级寄存器写使能
    input is_i_type                       // ID级指令是否为I型指令
);

// Load-Use冒险检测逻辑
always @(*) begin
    // 当EX级是加载指令且与ID级指令存在数据依赖时，产生阻塞
    if (is_i_type) begin
        // I型指令只检测rs寄存器依赖
        stall = (s_gpr_data_write_mem == 2'b10) &&    // EX级是加载指令(lw)
                reg_write_mem &&                       // EX级写寄存器
                rt_mem != 0 &&                        // 目标寄存器不是$0
                (rs_ex == rt_mem);                     // 只检测rs依赖
    end else begin
        // R型指令检测rs和rt寄存器依赖
        stall = (s_gpr_data_write_mem == 2'b10) &&    // EX级是加载指令(lw)
                reg_write_mem &&                       // EX级写寄存器
                rt_mem != 0 &&                        // 目标寄存器不是$0
                ((rs_ex == rt_mem) || (rt_ex == rt_mem)); // 检测rs和rt依赖
    end
end

endmodule