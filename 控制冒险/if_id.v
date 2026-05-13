module if_id(
    input clock,
    input reset,
    input stall,                         // 数据冒险阻塞信号
    input flush,                         // 控制冒险清除信号
    input [31:0] pc,
    input [31:0] instruction,
    output reg [31:0] pc_out,
    output reg [31:0] instruction_out
);

always @(posedge clock or negedge reset) begin
    if (!reset || (flush && !stall)) begin        // 复位或清除时置零
        pc_out <= 32'b0;
        instruction_out <= 32'b0;
    end else if (!stall) begin           // 只有在非阻塞状态下才更新
        pc_out <= pc;
        instruction_out <= instruction;
    end
    // 阻塞时保持原值不变
end

endmodule