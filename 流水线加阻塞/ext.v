module ext (output [31:0] imm32,
			input  [15:0] imm16,
			input         s_ext);

//{}拼接操作符可以把几个变量或立即数连接起来
assign imm32 = s_ext ? {{16{imm16[15]}},imm16} :
					   {{16{1'b0}}, imm16}     ;
endmodule
