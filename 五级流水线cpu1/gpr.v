module gpr( output [31:0] a    		,  
			output [31:0] b    		,
			input         clock     ,
			//input         reset     ,
			input         reg_write ,
			input  [4:0]  rs		, //读寄存器1
			input  [4:0]  rt		, //读寄存器2
			input  [4:0]  num_write , //写寄存器
			input  [31:0] data_write );//写数据 

reg [31:0] gp_registers[31:0];  //32个寄存器
integer i;

//读数据
//寄存器0的值永远为0	  
assign a = rs ? gp_registers[rs] : 0;    
assign b = rt ? gp_registers[rt] : 0;

always @(posedge clock/* , negedge reset */) 
   begin
      /* if(!reset)//异步复位
	     for(i=0; i<32; i=i+1)
		   gp_registers[i] <= 0;
	  else  */if(reg_write) //写数据
	          gp_registers[num_write] <= data_write;
   end
   
endmodule

module hilo(output [31:0] data_out ,
			input         s        ,//读选择信号，0：lo，1：hi
			input  [31:0] data_lo  ,
			input  [31:0] data_hi  ,
			input         clock    ,
			input         reset    ,
		    input         reg_write );

reg [31:0]	hi_reg, lo_reg;

//读操作
assign data_out = s ? hi_reg : lo_reg;

//写操作
always @(posedge clock, negedge reset)
begin
    if(!reset)//异步复位
	begin
	   hi_reg <= 0;
	   lo_reg <= 0;
	end	
	else if(reg_write)//写
	     begin
	          hi_reg <= data_hi;
	          lo_reg <= data_lo;
	     end
end 
endmodule