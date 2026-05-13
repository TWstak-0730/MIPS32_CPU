module mux2_1 #(parameter length = 32) (output [length-1:0] out,
										input  [length-1:0] in0,
										input  [length-1:0] in1,
										input               s   );

assign out = s ? in1 : in0;

endmodule
//////////////////////////////////////////
module mux3_1 #(parameter length = 32) (output [length-1:0] out,
                                        input  [length-1:0] in0,
                                        input  [length-1:0] in1,
                                        input  [length-1:0] in2,
                                        input  [1:0]        s   );

assign out = (s == 2'b00) ? in0 :
             (s == 2'b01) ? in1 :
			 (s == 2'b10) ? in2 :
			                in1 ;

/* always @(s,in1,in2,in3)
	case(s)
		2'b00: out = in1;
		2'b01: out = in2;
		2'b10: out = in3;
		default: out = in1;
	endcase
	
endmodule
 */							
endmodule

module mux4_1 #(parameter length = 32) (output [length-1:0] out,
										input  [length-1:0] in0,
                                        input  [length-1:0] in1,
                                        input  [length-1:0] in2,
                                        input  [length-1:0] in3,
                                        input  [1:0]        s   );

assign out = (s == 2'b00) ? in0 :
             (s == 2'b01) ? in1 :
			 (s == 2'b10) ? in2 :
			 (s == 2'b11) ? in3 :
			                in0 ;
					
endmodule

			 
