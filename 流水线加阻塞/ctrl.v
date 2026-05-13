`include "header.v"
module ctrl(output       mem_write		  ,
			output       reg_write		  ,
			output [3:0] aluop			  ,
            output 	     s_alu_in1        ,
            output 	     s_alu_in2        ,
            output [1:0] s_gpr_num_write  ,
            output 	     s_ext			  ,
            output [1:0] s_gpr_data_write ,
            output [1:0] s_npc			  ,
            output [1:0] s_field		  ,
            output       s_sign		      ,
			output       s_hi_lo		  ,
			output		 hilo_write       ,
			
            input  [5:0] op			      ,
            input  [5:0] funct			  ,
            input  [4:0] rt			      ,
            input        branch_cond        );
			
assign reg_write = (op == `OP_SW)   || (op == `OP_SB) || (op == `OP_SH) ?  1'b0 :
				   (op == `OP_BEQ)  || (op == `OP_BNE)     				?  1'b0 :
				   (op == `OP_BLTZ) || (op == `OP_BLEZ)             	?  1'b0 :
				   (op == `OP_BGTZ) || (op == `OP_BGEZ)     			?  1'b0 :
				   (op == `OP_J)                           				?  1'b0 : 
				   (op == `OP_R)&&(funct == `FUNCT_JR)     				?  1'b0 :
				   (op == `OP_R)&&(funct == `FUNCT_MULT)				?  1'b0 :
     			   (op == `OP_R)&&(funct == `FUNCT_DIV) 				?  1'b0 :
																		   1'b1 ;			

assign mem_write =  (op == `OP_SW) ? 1'b1 :
					(op == `OP_SB) ? 1'b1 :
					(op == `OP_SH) ? 1'b1 :
							         1'b0 ;	
									 
//s_alu_in1确定ALU模块的输入1是读寄存器1还是移位字段shamt
assign s_alu_in1 = (op == `OP_R) && (funct == `FUNCT_SLL) ? 0 :
		           (op == `OP_R) && (funct == `FUNCT_SRA) ? 0 :
				   (op == `OP_R) && (funct == `FUNCT_SRL) ? 0 :
				                                            1 ;
																												
//s_alu_in2信号确定ALU模块的输入2是来自GPR模块的读寄存器2还是立即数。（0：立即数； 1：读寄存器2）															
assign s_alu_in2 = (op == `OP_R  ) ? 1 :
                   (op == `OP_BEQ) ? 1 :
                   (op == `OP_BNE) ? 1 :		   
				                     0 ;  
									 
//s_gpr_num_write信号确定gpr写寄存器号是指令的rd字段还是rt字段还是31（jal指令需要写31号寄存器）
assign s_gpr_num_write =   (op == `OP_R  )  ? `S_RD ://R型指令		
				           (op == `OP_JAL)  ? `S_31	:
				                              `S_RT ;//I型指令
											  
//s_gpr_data_write信号确定gpr写寄存器的数据是来自DM模块的输出dataout，还是pc+4，还是ALU模块的输出c
assign s_gpr_data_write	= (op == `OP_LW ) ? `S_DATAOUT :
						  (op == `OP_LB ) ? `S_DATAOUT :
						  (op == `OP_LBU) ? `S_DATAOUT :
						  (op == `OP_LH ) ? `S_DATAOUT :
						  (op == `OP_LHU) ? `S_DATAOUT :
						  (op == `OP_JAL) ? `S_PC4     :
						  (op == `OP_R) &&(funct == `FUNCT_JALR) ? `S_PC4 :
						  (op == `OP_R) &&(funct == `FUNCT_MFLO) ? `S_HILO:
						  (op == `OP_R) &&(funct == `FUNCT_MFHI) ? `S_HILO:
						                    `S_C       ;
											
//s_npc信号确定npc值
assign s_npc = (op == `OP_R   ) && (funct == `FUNCT_JR)      ? `REG_ADDR   :  //jr 
               (op == `OP_R   ) && (funct == `FUNCT_JALR)    ? `REG_ADDR   :  //jalr                                                            
			   (op == `OP_BEQ ) && ~branch_cond              ? `BRANCH_ADDR:  //beq
			   (op == `OP_BNE ) && branch_cond               ? `BRANCH_ADDR:  //bnz
			    //bgez 和 bltz 的op字段相同，通过rt字段判断是哪条指令
			   (op == `OP_BGEZ) && (rt == 1) && ~branch_cond ? `BRANCH_ADDR:  //bgez
			   (op == `OP_BLTZ) && (rt == 0) && branch_cond  ? `BRANCH_ADDR:  //bltz
			   (op == `OP_BGTZ) && branch_cond               ? `BRANCH_ADDR:  //bgtz 
               (op == `OP_BLEZ) && ~branch_cond              ? `BRANCH_ADDR:  //blez			   
			   (op == `OP_JAL ) || (op == `OP_J)             ? `ABS_ADDR   :  //j jal
 				                                               `NORMAL_ADDR; 
												
//ALU模块的功能选择信号
assign  aluop = (op == `OP_R   ) && (funct  == `FUNCT_SUBU)                            ? `SUB      :	
				(op == `OP_R   ) && (funct  == `FUNCT_AND )                            ? `AND      : 	
				(op == `OP_R   ) && (funct  == `FUNCT_OR  )                            ? `OR       :	
				(op == `OP_R   ) && (funct  == `FUNCT_SLT )                            ? `SLT      :
				(op == `OP_R   ) && (funct  == `FUNCT_SLTU )                           ? `SLTU     :
				(op == `OP_R   ) && ((funct == `FUNCT_SLL ) || (funct == `FUNCT_SLLV)) ? `SLL      :
				(op == `OP_R   ) && ((funct == `FUNCT_SRA ) || (funct == `FUNCT_SRAV)) ? `SRA      :
				(op == `OP_R   ) && ((funct == `FUNCT_SRL ) || (funct == `FUNCT_SRLV)) ? `SRL      :
				(op == `OP_R   ) && (funct  == `FUNCT_XOR )                            ? `XOR      :
				(op == `OP_R   ) && (funct  == `FUNCT_MULT )                           ? `MULT     :
				(op == `OP_R   ) && (funct  == `FUNCT_DIV )                            ? `DIV      :
				(op == `OP_ANDI)              		                                   ? `AND      :
				(op == `OP_ORI )  					                                   ? `OR       : 
                (op == `OP_LUI ) 				                                       ? `LUI      : 
				(op == `OP_SLTI) 				                                       ? `SLT      :
				(op == `OP_SLTIU) 				                                       ? `SLTU     :
				(op == `OP_BEQ ) || (op == `OP_BNE)                                    ? `SUB      : 
				(op == `OP_BGEZ) || (op == `OP_BLTZ)								   ? `BGEZ_BLTZ:
				(op == `OP_BGTZ) || (op == `OP_BLEZ)								   ? `BGTZ_BLEZ:
				(op == `OP_SLTI)                                                       ? `SLT      :
				(op == `OP_SLTIU)                                                      ? `SLTU     :
				(op == `OP_XORI)                                                       ? `XOR      :
				                                                                         `ADD      ;
//1:符号扩展，0：0扩展		//只有两个逻辑运算需要0扩展；其他运算需要符号扩展或者无所谓						   
assign s_ext =  (op == `OP_ANDI) ? `S_ZERO :
			    (op == `OP_ORI ) ? `S_ZERO :
				(op == `OP_XORI) ? `S_ZERO :
								   `S_SIGN ;									   

//存储器操作指令的位宽
assign s_field = (op == `OP_LB) || (op == `OP_LBU) || (op == `OP_SB) ? `S_BYTE     :
				 (op == `OP_LH) || (op == `OP_LHU) || (op == `OP_SH) ? `S_HALFWORD :
				                                                       `S_WORD     ;
//存储器操作指令的符号
assign s_sign =  (op == `OP_LB ) || (op == `OP_LH ) ? `S_S :
				 (op == `OP_LBU) || (op == `OP_LHU) ? `S_U :	
                                                      `S_U ;

assign s_hi_lo = (op == `OP_R)&&(funct == `FUNCT_MFLO)?`S_LO:
				 (op == `OP_R)&&(funct == `FUNCT_MFHI)?`S_HI:
				                                       `S_LO;
														
assign hilo_write = (op == `OP_R)&&(funct == `FUNCT_MULT)? 1:
     				(op == `OP_R)&&(funct == `FUNCT_DIV) ? 1:
														   0;
endmodule


	