module im(output [31:0] instruction,
          input [31:0]  pc          );

wire [11:0] addr;

reg [31:0] ins_memory[1023:0]; //4k指令存储器

assign addr = pc[11:0];
assign instruction = ins_memory[addr/4]; //指令输出 

endmodule
