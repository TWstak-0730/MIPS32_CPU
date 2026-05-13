module pc(  output reg [31:0] pc   ,
			input        	  clock,
			input        	  reset,
			input [31:0] 	  npc   ); 
   
always @(posedge clock or negedge reset)
begin
   if(!reset)//低电平有效
     pc <= 32'h0000_3000;  //reset
   else //reset信号高电平且clock上升沿
     pc <= npc;   //store npc 
end

endmodule



