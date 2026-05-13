`include "header.v"
//Verilog HDL程序是由模块构成的。每个模块的内容都是嵌在module和endmodule两个语句之间。
//每个模块实现特定的功能。模块可以进行层次嵌套。
module dm(  //端口说明 input output 默认为wire类型
			output [31:0] data_out  , //定义位宽：[位宽-1 ：0]
			input         clock		,
			input 		  mem_write	,
			input  [1:0]  s_field	,
			input  		  s_sign	,
			input  [31:0] address	,
			input  [31:0] data_in	);  //<模块名> (<端口列表>)

//定义内部信号，变量
reg [31:0] data_memory[1023:0]; //4K数据存储器
wire [31:0] t_data;

//读数据	
//半字地址最低地址位必须为0
wire [31:0] t = address[1:0]<<3; //address低两位确定哪个字节或半字	

assign t_data =   data_memory[address>>2] >> t; // 把需要写入的字节或半字移到最右边                  
							   
assign data_out = (s_field == `S_BYTE    ) && (s_sign == `S_S) ? {{24{t_data[7]}},t_data[7:0]}   :  //lb
				  (s_field == `S_HALFWORD) && (s_sign == `S_S) ? {{16{t_data[15]}},t_data[15:0]} :  //lh
				  (s_field == `S_BYTE    ) && (s_sign == `S_U) ? {{24{1'b0}},t_data[7:0]}        :  //lbu
				  (s_field == `S_HALFWORD) && (s_sign == `S_U) ? {{16{1'b0}},t_data[15:0]}       :  //lhu
				                                                 t_data  ;                          //lw										   
										   
//注意：store指令只存储对应的字节或者半字，其他部分不变
always @(posedge clock) 
    begin
       if(mem_write)//写数据
		case(s_field)
			`S_BYTE  :           //sb
				case(address[1:0]) //根据address低两位确定把data_in的最低字节写入dm对应地址的哪个字节     
					2'b00:   data_memory[address>>2][7  :  0]   <= data_in[7:0];
					2'b01:   data_memory[address>>2][15 :  8]   <= data_in[7:0];
					2'b10:   data_memory[address>>2][23 : 16]   <= data_in[7:0];
					2'b11:   data_memory[address>>2][31 : 24]   <= data_in[7:0];
					default: data_memory[address>>2][7  :  0]   <= data_in[7:0];
				endcase				
			`S_HALFWORD:      //sh
				case(address[1])  //根据address的次低位确定把data_in的低半字写入dm对应地址的哪个半字
					1'b0:    data_memory[address>>2][15 :  0]   <= data_in[15:0];
					1'b1:    data_memory[address>>2][31 : 16]   <= data_in[15:0];
					default: data_memory[address>>2][15 :  0]   <= data_in[15:0];
				endcase	
			default:      data_memory[address>>2] <= data_in;  
		endcase
    end 

endmodule	
