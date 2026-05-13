module exe_mem(
    input clock,
    input reset,
    input [31:0] naddr_in,
    input stall,                         // 添加阻塞信号
    input [31:0] pc,
    input [31:0] alu_result,
    input [31:0] b,
    input [4:0] num_write,
    input mem_write,
    input [1:0]s_data_write,
    input reg_write,
    input [1:0]s_field,
    input s_sign,
    input hilo_write,
    input [31:0] hilo_in,
    input [31:0] hi,
    input [4:0] rs,
    input [4:0] rt,
    input s_hi_lo,
    input [5:0] op,
    output reg [31:0] naddr_out,         // 添加阻塞信号
    output reg [31:0] pc_out ,
    output reg [31:0] alu_result_out ,
    output reg [31:0] b_out ,
    output reg [4:0] num_write_out,
    output reg mem_write_out,
    output reg [1:0]s_data_write_out,
    output reg reg_write_out,
    output reg [1:0]s_field_out,
    output reg s_sign_out,
    output reg hilo_write_out,
    output reg [31:0] hilo_out,
    output reg [31:0] hi_out,
    output reg [4:0] rs_out,
    output reg [4:0] rt_out,
    output reg s_hi_lo_out,
    output reg [5:0] op_out
);

always @(posedge clock or negedge reset) begin
    if ((!reset)||stall) begin
        pc_out <= 32'b0;
        alu_result_out <= 32'b0;
        b_out <= 32'b0;
        num_write_out <= 5'b0;
        mem_write_out <= 1'b0;
        s_data_write_out <= 2'b0;
        reg_write_out <= 1'b0;
        s_field_out <= 2'b0;
        s_sign_out <= 1'b0;
        hilo_write_out <= 1'b0;
        hilo_out <= 32'b0;
        hi_out <= 32'b0;
        rs_out <= 5'b0;
        rt_out <= 5'b0;
        s_hi_lo_out <= 1'b0;
        naddr_out <= 32'b0; // 添加阻塞信号
        op_out <= 6'b0;
    end else begin
        // EXE/MEM寄存器正常更新，不受stall影响
        pc_out <= pc;
        alu_result_out <= alu_result;
        b_out <= b;
        num_write_out <= num_write;
        mem_write_out <= mem_write;
        s_data_write_out <= s_data_write;
        reg_write_out <= reg_write;
        s_field_out <= s_field;
        s_sign_out <= s_sign;
        hilo_write_out <= hilo_write;
        hilo_out <= hilo_in;
        hi_out <= hi;
        rs_out <= rs;
        rt_out <= rt;
        s_hi_lo_out <= s_hi_lo;
        naddr_out <= naddr_in;
        op_out <= op;
    end
end

endmodule