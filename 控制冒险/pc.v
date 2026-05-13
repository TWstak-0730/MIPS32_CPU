module pc(  output reg [31:0] pc   ,
            input        	  clock,
            input        	  reset,
            input             stall,    // 添加阻塞信号
            input [31:0] 	  npc   ); 
   
always @(posedge clock or negedge reset)
begin
   if(!reset)//低电平有效
     pc <= 32'h0000_3000;  //reset
   else if (!stall)        // 只有在非阻塞状态下才更新PC
     pc <= npc;   //store npc 
   // 阻塞时PC保持不变
end

endmodule



