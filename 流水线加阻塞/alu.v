`include "header.v"
module alu( output reg [31:0] c          , 
			output reg [31:0] hi         ,
			output            branch_cond,
			input  	   [31:0] a          ,
			input  	   [31:0] b          ,
			input  	   [3:0]  aluop      );

//用always语句实现组合逻辑
always @(*)
	case(aluop)
		`ADD: c = a + b;
		`SUB: c = a - b;		
		`AND: c = a & b;
		`OR:  c = a | b;
		//注意verilog中<是无符号数比较
		`SLT: c = a[31] == b[31]  ? (a < b) :  //同号时
		          a[31] == 1'b1   ?    1    :  //异号时，a是负数，b是正数
				                       0    ;  //异号时，其他情况
		`SLTU:c = a<b;
		`LUI: c = b << 16;   //立即数写入高半字
		`SLL: c = b << a;
		`SRA: begin
			  c = ({32{b[31]}} << (32-a[4:0])) | (b >> a[4:0]);
			  //c = $signed(b)>>a[4:0];
			  end
		`SRL: c = b >> a;	
		`XOR: c = a^b;
		`MULT: {hi,c} = $signed(a)*$signed(b);
		`DIV:  begin
		          c  = $signed(a)/$signed(b);
				  hi = $signed(a)%$signed(b);
		       end
		default: c = a + b;
	endcase

 assign  branch_cond = (aluop == `SUB ) 	 ?   |c         :   //beq    //bne
                       (aluop == `BGEZ_BLTZ) ? a[31]        :   //a<0 bltz  //bgez (>=)
				       (aluop == `BGTZ_BLEZ) ? ~a[31] && |a :   //a>0   bgtz //blez (<=)
												 0          ;
							
endmodule
