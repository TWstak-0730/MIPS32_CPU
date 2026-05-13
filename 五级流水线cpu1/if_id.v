module if_id(
    input clock,
    input reset,
    input [31:0] pc,
    input [31:0] instruction,
    output reg [31:0] pc_out,
    output reg [31:0] instruction_out
);

always @(posedge clock or negedge reset) begin
    
    if (!reset) begin
        pc_out <= 32'b0;
        instruction_out <= 32'b0;
    end else begin
        pc_out <= pc;
        instruction_out <= instruction;
    end
end

endmodule