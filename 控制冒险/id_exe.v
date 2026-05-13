module id_exe(
    input clock,
    input reset,
    input stall,
    input flush,
    input [31:0] naddr_in,                         // 添加阻塞信号
    input [31:0] pc,
    input [31:0] a, b,
    input [31:0] imm32,
    input [4:0] num_write,
    input [3:0] alu_op,
    input s_a,
    input s_b,
    input mem_write,
    input [1:0]s_data_write,
    input reg_write,
    input [4:0]shamt,
    input [1:0]s_field,
    input s_sign,
    input hilo_write,
    input [31:0] hilo_in,
    input [4:0] rs,
    input [4:0] rt,
    input s_hi_lo,
    input [5:0] op,
    output reg [31:0] naddr_out,
    output reg [31:0] pc_out ,
    output reg [31:0] a_out , b_out ,
    output reg [31:0] imm32_out ,
    output reg [4:0] num_write_out,
    output reg [3:0] alu_op_out,
    output reg s_a_out,
    output reg s_b_out,
    output reg mem_write_out,
    output reg [1:0]s_data_write_out,
    output reg reg_write_out,
    output reg [4:0]shamt_out,
    output reg [1:0]s_field_out,
    output reg s_sign_out,
    output reg hilo_write_out,
    output reg [31:0] hilo_out,
    output reg [4:0] rs_out,
    output reg [4:0] rt_out,
    output reg s_hi_lo_out,
    output reg [5:0] op_out
);

always @(posedge clock or negedge reset) begin
    if (!reset || (flush && !stall)) begin
        pc_out <= 32'b0;
        a_out <= 32'b0;
        b_out <= 32'b0;
        imm32_out <= 32'b0;
        num_write_out <= 5'b0;
        alu_op_out <= 4'b0;
        s_a_out <= 1'b0;
        s_b_out <= 1'b0;
        mem_write_out <= 1'b0;
        s_data_write_out <= 2'b0;
        reg_write_out <= 1'b0;
        shamt_out <= 5'b0;
        s_field_out <= 2'b0;
        s_sign_out <= 1'b0;
        hilo_write_out <= 1'b0;
        hilo_out <= 32'b0;
        rs_out <= 5'b0;
        rt_out <= 5'b0;
        s_hi_lo_out <= 1'b0;
        naddr_out <= 32'b0; // 初始化naddr_out
        op_out <= 6'b0;
    end else if (!stall) begin
        pc_out <= pc;
        a_out <= a;
        b_out <= b;
        imm32_out <= imm32;
        num_write_out <= num_write;
        alu_op_out <= alu_op;
        s_a_out <= s_a;
        s_b_out <= s_b;
        mem_write_out <= mem_write;
        s_data_write_out <= s_data_write;
        reg_write_out <= reg_write;
        shamt_out <= shamt;
        s_field_out <= s_field;
        s_sign_out <= s_sign;
        hilo_write_out <= hilo_write;
        hilo_out <= hilo_in;
        rs_out <= rs;
        rt_out <= rt;
        s_hi_lo_out <= s_hi_lo;
        naddr_out <= naddr_in; // 更新naddr_out
        op_out <= op;
    end
end

endmodule