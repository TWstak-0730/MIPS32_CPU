module mem_wb(
    input clock,
    input reset,
    input [31:0] naddr_in,
    input [31:0] pc,
    input [31:0] alu_result,
    input [31:0] mem_data,
    input [4:0] num_write,
    input [1:0]s_data_write,
    input reg_write,
    input hilo_write,
    input [31:0] hilo_in,
    input [31:0] hi,
    input [4:0] rs,
    input [4:0] rt,
    input s_hi_lo,
    output reg [31:0] naddr_out,
    output reg [31:0] pc_out ,
    output reg [31:0] alu_result_out ,
    output reg [31:0] mem_data_out ,
    output reg [4:0] num_write_out,
    output reg [1:0]s_data_write_out,
    output reg reg_write_out,
    output reg hilo_write_out,
    output reg [31:0] hilo_out ,
    output reg [31:0] hi_out ,
    output reg [4:0] rs_out,
    output reg [4:0] rt_out,
    output reg s_hi_lo_out
);

always @(posedge clock or negedge reset) begin
    if (!reset) begin
        pc_out <= 32'b0;
        alu_result_out <= 32'b0;
        mem_data_out <= 32'b0;
        num_write_out <= 5'b0;
        s_data_write_out <= 2'b0;
        reg_write_out <= 1'b0;
        hilo_write_out <= 1'b0;
        hilo_out <= 32'b0;
        hi_out <= 32'b0;
        rs_out <= 5'b0;
        rt_out <= 5'b0;
        naddr_out <= 32'b0; // 初始化naddr_out
        s_hi_lo_out <= 1'b0;
    end else begin
        pc_out <= pc;
        alu_result_out <= alu_result;
        mem_data_out <= mem_data;
        num_write_out <= num_write;
        s_data_write_out <= s_data_write;
        reg_write_out <= reg_write;
        hilo_write_out <= hilo_write;
        hilo_out <= hilo_in;
        hi_out <= hi;
        rs_out <= rs;
        rt_out <= rt;
        s_hi_lo_out <= s_hi_lo;
        naddr_out <= naddr_in; // 更新naddr_out
    end
end

endmodule