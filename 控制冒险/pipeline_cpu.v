`include "header.v"
module pipeline_cpu(input clock,
				  input reset );
wire bjump;
wire [31:0] pc_if,
            pc_id,
            pc_ex,
            pc_mem,
            pc_wb;
wire [31:0] normal_addr,
            normal_addr_ex,
            normal_addr_mem,
            normal_addr_wb;
wire [31:0] npc;
wire [31:0] instruction,
            instruction_id;
wire [31:0] a,b,c,hi,a_ex,b_ex,alu_result_mem,alu_result_wb,b_mem;
wire branch_cond;
wire stall;
//控制信号
wire [3:0]  aluop,aluop_ex;
wire  		s_alu_in1,
            s_a;
wire  		s_alu_in2,
            s_b;       
wire [1:0]  s_gpr_num_write;
wire 		s_ext;
wire [1:0]  s_gpr_data_write,s_gpr_data_write_ex,
            s_gpr_data_write_mem,
            s_gpr_data_write_wb;
wire [1:0]  s_npc;
wire [1:0]  s_field,
            s_field_ex,
            s_field_mem;
wire  		s_sign,
            s_sign_ex,
            s_sign_mem;
wire        s_hi_lo,
            s_hi_lo_ex,
            s_hi_lo_mem,
            s_hi_lo_wb;
wire hilo_write,
    hilo_write_ex,
     hilo_write_mem,
     hilo_write_wb;
wire reg_write;
wire mem_write;
wire reg_write_id,
     reg_write_ex,
     reg_write_mem,
     reg_write_wb;
wire mem_write_id,
     mem_write_ex,
     mem_write_mem;
wire [31:0] hi_ex, hi_mem, hi_wb;
wire s_a_forward,
     s_b_forward;
wire s_hilo_forward;
wire s_dm_forward,
s_dm_forward_wb;

wire s_hilo_forward_wb;
// 添加新的前向控制信号
wire s_a_forward_mem;
wire s_b_forward_mem;
wire s_a_forward_wb;
wire s_b_forward_wb;

// 前向控制信号
wire [1:0] s_forward_a;
wire [1:0] s_forward_b;
wire [1:0] s_forward_hilo;

//指令字段
wire [5:0]  op,
            op_ex,
            op_mem,
            op_wb;
wire [5:0]  funct;
wire [4:0]  rs,
            rs_ex,
            rs_mem,
            rs_wb;
wire [4:0]  rt,
            rt_ex,
            rt_mem,
            rt_wb;
wire [4:0]  rd;
wire [4:0]  shamt,
            shamt_ex;
wire [15:0] imm16;
wire [25:0] instr_index;
//
wire [31:0] imm32,imm32_ex;
wire [31:0] alu_in1;
wire [31:0] alu_in2;
wire [4:0]  num_write,
            num_write_ex,
            num_write_mem,
            num_write_wb;
wire [31:0] data_write;
wire [31:0] data_out_mem,data_out_wb;
wire [31:0] hilo_out,
            hilo_out_ex,
            hilo_out_mem,
            hilo_out_wb;
wire is_jump;                           // 跳转指令识别信号
wire flush;  
pc PC(.pc   (pc_if   ),
      .clock(clock),
      .reset(reset),
      .stall(stall), // 暂时不处理阻塞信号
      .npc  (npc  ) );

assign normal_addr = pc_if + 4;
//四选一选择器，确定npc
assign npc = (s_npc == `ABS_ADDR   ) ? {pc_id[31:28], instr_index, 2'b00} ://j jal 
			 (bjump) ? normal_addr_ex + (imm32_ex<<2) - 4       ://beq bne bgez bltz bgtz blez
			 (s_npc == `REG_ADDR   ) ?  a                              ://jr
			                            normal_addr                    ;//顺序执行
assign is_jump = (s_npc == `ABS_ADDR) || (s_npc == `REG_ADDR);
assign flush = is_jump;
im IM(.instruction(instruction),
      .pc         (pc_if         ));

if_id IF_ID(.clock      (clock      ),
          .reset      (reset      ),
          .stall      (stall      ),     // 数据冒险阻塞信号
          .flush      (flush||bjump      ),     // 控制冒险清除信号
          .pc         (pc_if           ),
          .instruction (instruction),
          .pc_out     (pc_id     ),
          .instruction_out(instruction_id));

assign op 			= instruction_id[31:26];
assign rs 			= instruction_id[25:21];
assign rt 			= instruction_id[20:16];
assign rd 			= instruction_id[15:11];
assign funct 		= instruction_id[5:0]  ;
assign imm16 		= instruction_id[15:0] ;
assign instr_index  = instruction_id[25:0] ;
assign shamt 		= instruction_id[10:6] ; 

ctrl CTRL(.mem_write	   (mem_write	    ),
		  .reg_write	   (reg_write	    ),
		  .aluop		   (aluop		    ),
		  .s_alu_in1       (s_alu_in1       ),
		  .s_alu_in2	   (s_alu_in2	    ),
		  .s_gpr_num_write (s_gpr_num_write ),
		  .s_ext	       (s_ext	        ),
		  .s_gpr_data_write(s_gpr_data_write),
		  .s_npc  		   (s_npc  		    ),
		  .s_field		   (s_field		    ),
		  .s_sign		   (s_sign		    ),
		  .s_hi_lo	       (s_hi_lo	        ),
		  .hilo_write      (hilo_write      ),
		  .op			   (op			    ),
		  .funct		   (funct		    ),
		  .rt  			   (rt  			),
		  .branch_cond	   (branch_cond		) );
assign reg_write_id = reg_write;
assign mem_write_id = mem_write;		 
ext EXT(.imm32(imm32),
        .imm16(imm16),
        .s_ext(s_ext) );

//该选择器确定GPR模块写寄存器是rt还是rd还是说31（jal指令需要把pc+4存入31号寄存器）
mux3_1 #(5) MUX_GPR_NUM_WRITE(.out(num_write      ),
                              .in0(rd             ),
                              .in1(rt             ),
                              .in2(5'b11111       ),
                              .s  (s_gpr_num_write) );
//							  							  
gpr GPR(.a			(a			) ,
        .b			(b			) ,
        .clock		(clock		) ,
		//.reset		(reset		) ,
        .reg_write	(reg_write_wb	) ,
        .num_write	(num_write_wb	) ,
        .rs			(s_npc == `REG_ADDR ? 5'b11111 : rs		) ,
        .rt			(rt			) ,
        .data_write (data_write ));
//
hilo HILO(.data_out (hilo_out ),
	 .s        (s_hi_lo  ),
	 .data_lo  (alu_result_wb        ),
	 .data_hi  (hi_wb       ),
	 .clock    (clock    ),
	 .reset    (reset    ),
	 .reg_write(hilo_write_wb));
id_exe ID_EXE(
    .clock          (clock          ),
    .reset          (reset          ),
    .naddr_in       (normal_addr    ), // 添加阻塞信号
    .stall          (stall          ), // 添加阻塞信号\
    .flush          (bjump), // 添加清除信号
    .pc             (pc_id          ),
    .a              (a              ),
    .b              (b              ),
    .imm32          (imm32          ),
    .num_write      (num_write      ),
    .alu_op         (aluop          ), // 修改这里
    .s_a            (s_alu_in1      ),
    .s_b            (s_alu_in2      ),
    .mem_write      (mem_write_id   ),
    .s_data_write   (s_gpr_data_write),
    .reg_write      (reg_write_id   ),
    .shamt          (shamt          ),
    .s_field        (s_field        ),
    .s_sign         (s_sign         ),
    .hilo_write     (hilo_write     ),
    .hilo_in        (hilo_out       ),
    .rs             (rs             ),
    .rt             (rt             ),
    .s_hi_lo        (s_hi_lo        ),
    .naddr_out      (normal_addr_ex ), // 添加阻塞信号
    .op             (op             ),
    .pc_out         (pc_ex          ),
    .a_out          (a_ex           ),
    .b_out          (b_ex           ),
    .imm32_out      (imm32_ex       ),
    .num_write_out  (num_write_ex   ),
    .alu_op_out     (aluop_ex       ), // 修改这里
    .s_a_out        (s_a            ),
    .s_b_out        (s_b            ),
    .mem_write_out  (mem_write_ex   ),
    .s_data_write_out(s_gpr_data_write_ex),
    .reg_write_out  (reg_write_ex   ),
    .shamt_out      (shamt_ex       ),
    .s_field_out    (s_field_ex     ),
    .s_sign_out     (s_sign_ex      ),
    .hilo_write_out (hilo_write_ex  ),
    .hilo_out       (hilo_out_ex    ),
    .rs_out         (rs_ex         ),
    .rt_out         (rt_ex         ),
    .s_hi_lo_out    (s_hi_lo_ex    ),
    .op_out         (op_ex         )
    );

wire [31:0] a_in;
wire [31:0] b_in;
wire [31:0] hl_in;
wire [31:0] b_mem_in;
assign s_hilo_forward = (s_gpr_data_write_ex == 2'b11 && hilo_write_mem);
assign s_dm_forward = (s_gpr_data_write_ex == 2'b10 && reg_write_mem && rt_ex == num_write_mem && num_write_mem);
assign s_hilo_forward_wb = (s_gpr_data_write_ex == 2'b11 && hilo_write_wb);
assign s_dm_forward_wb = (s_gpr_data_write_ex == 2'b10 && reg_write_wb && rt_ex == num_write_wb && num_write_wb);
// 前向控制模块实例化
forward_ctrl FORWARD_CTRL(
    .s_forward_a(s_forward_a),
    .s_forward_b(s_forward_b), 
    .s_forward_hilo(s_forward_hilo),
    .reg_write_mem(reg_write_mem),
    .reg_write_wb(reg_write_wb),
    .num_write_mem(num_write_mem),
    .num_write_wb(num_write_wb),
    .rs(rs_ex),
    .rt(rt_ex),
    .hilo_write_mem(hilo_write_mem),
    .hilo_write_wb(hilo_write_wb),
    .s_hi_lo(s_hi_lo_ex)
);

// 操作数A前向选择
mux4_1 MUX_A_FORWARD(
    .out(a_in),
    .in0(a_ex),              // 来自ID/EXE寄存器
    .in1(data_write),        // 来自WB级
    .in2(alu_result_mem),    // 来自MEM级
    .in3(hi_mem),            // 来自MEM级HI寄存器
    .s(s_forward_a)
);

// 操作数B前向选择
mux4_1 MUX_B_FORWARD(
    .out(b_in),
    .in0(b_ex),              // 来自ID/EXE寄存器
    .in1(data_write),        // 来自WB级
    .in2(alu_result_mem),    // 来自MEM级
    .in3(hi_mem),            // 来自MEM级HI寄存器
    .s(s_forward_b)
);

//该选择器确定ALU模块的第一个输入是移位数还是GPR模块的寄存器1的值
mux2_1 MUX_ALU_IN1(.out(alu_in1           ),
                   .in0({{27{1'b0}},shamt_ex}),
                   .in1(a_in        		  ),
                   .s  (s_a		  ));


//该选择器确定ALU模块的第二个输入是立即数还是GPR模块的寄存器2的值
mux2_1 MUX_ALU_IN2(.out(alu_in2  ),
                   .in0(imm32_ex    ),
                   .in1(b_in         ),
                   .s  (s_b) );
mux4_1 MUX_HILO_FORWARD(.out(hl_in),
                   .in0(hilo_out_ex),
                   .in1((s_hi_lo_ex ? hi_wb : alu_result_wb) ),
                   .in2(s_hi_lo_ex ? hi_mem : alu_result_mem),
                   .in3(s_hi_lo_ex ? hi_mem : alu_result_mem),
                   .s  ({s_hilo_forward,s_hilo_forward_wb}) );
alu ALU(.c          (c          ),
        .hi         (hi         ),
        .branch_cond(branch_cond),
        .a          (alu_in1    ),
        .b          (alu_in2    ),
        .aluop      (aluop_ex      ));
assign bjump = (op_ex == `OP_BEQ && c==0)|| (op_ex == `OP_BNE && c!=0);// 分支跳转条件
exe_mem EXE_MEM(.clock          (clock          ),
                  .reset          (reset          ),
                  .stall          (stall          ),    // 添加stall端口，但设置为0（EXE/MEM不需要阻塞）
                  .naddr_in       (normal_addr_ex ),
                  .pc             (pc_ex          ),
                  .alu_result     (s_hilo_forward ? (s_hi_lo_ex ? hi_mem : alu_result_mem) : s_hilo_forward_wb ? (s_hi_lo_ex ? hi_wb : alu_result_wb) : c),
                  .b          (s_forward_b == 2'b10 ? alu_result_mem : (s_forward_b == 2'b01 ? alu_result_wb : b_ex)),
                  .num_write      (num_write_ex      ),
                  .mem_write      (mem_write_ex      ),
                  .s_data_write   (s_gpr_data_write_ex),
                  .reg_write      (reg_write_ex      ),
                    .s_field        (s_field_ex        ),
                    .s_sign         (s_sign_ex         ),
                    .hilo_write     (hilo_write_ex     ),
                    .hilo_in        (hl_in      ),
                    .hi          (hi        ),
                  .rs             (rs_ex          ),
                  .rt             (rt_ex          ),
                  .s_hi_lo        (s_hi_lo_ex     ),
                    .naddr_out      (normal_addr_mem ), // 添加阻塞信号
                  .pc_out         (pc_mem         ),
                  .alu_result_out (alu_result_mem              ),
                  .b_out      (b_mem              ),
                  .num_write_out  (num_write_mem      ),
                  .mem_write_out  (mem_write_mem      ),
                  .s_data_write_out(s_gpr_data_write_mem),
                  .reg_write_out  (reg_write_mem      ),
                  .s_field_out    (s_field_mem       ),
                  .s_sign_out     (s_sign_mem        ),
                  .hilo_write_out (hilo_write_mem    ),
                  .hilo_out       (hilo_out_mem     ),
                  .hi_out         (hi_mem          ),
                  .rs_out         (rs_mem          ),
                  .rt_out         (rt_mem          ),
                  .s_hi_lo_out    (s_hi_lo_mem     )
                  );

dm DM(.data_out (data_out_mem ) ,
      .clock    (clock    ) ,
      .mem_write(mem_write_mem) ,
      .s_field  (s_field_mem  ) ,
      .s_sign   (s_sign_mem   ) ,
      .address  (alu_result_mem) ,
      .data_in  (b_mem        ));

mem_wb MEM_WB(.clock          (clock          ),
                  .reset          (reset          ),
                  // 移除stall端口连接
                  .pc             (pc_mem         ),
                    .naddr_in       (normal_addr_mem ), // 添加阻塞信号
                  .alu_result     (alu_result_mem     ),
                  .mem_data       (data_out_mem       ),
                  .num_write      (num_write_mem      ),
                  .s_data_write   (s_gpr_data_write_mem),
                  .reg_write      (reg_write_mem      ),
                    .hilo_write     (hilo_write_mem     ),
                    .hilo_in        (hilo_out_mem      ),
                    .hi          (hi_mem          ),
                  .rs             (rs_mem          ),
                  .rt             (rt_mem          ),
                  .s_hi_lo        (s_hi_lo_mem     ),
                    .naddr_out      (normal_addr_wb ), // 添加阻塞信号
                  .pc_out         (pc_wb          ),
                  .alu_result_out (alu_result_wb              ),
                  .mem_data_out   (data_out_wb       ),
                  .num_write_out  (num_write_wb      ),
                  .s_data_write_out(s_gpr_data_write_wb),
                  .reg_write_out  (reg_write_wb      ),
                  .hilo_write_out (hilo_write_wb    ),
                  .hilo_out       (hilo_out_wb     ),
                    .hi_out         (hi_wb          ),
                  .rs_out         (rs_wb          ),
                  .rt_out         (rt_wb          ),
                  .s_hi_lo_out    (s_hi_lo_wb     )
                  );
//该选择器确定GPR模块写入寄存器的数据来自DM模块的输出还是ALU模块的输出还是pc+4（normal_addr）
mux4_1 #(32) MUX_GPR_IN(.out(data_write      ),
                        .in0(normal_addr_wb-4  ),
                        .in1(alu_result_wb               ),
                        .in2(data_out_wb        ),
						            .in3(hilo_out_wb        ),
                        .s  (s_gpr_data_write_wb) );
hazard_detect HAZARD_DETECT(
    .stall(stall),                    // 阻塞信号
    .rs_ex(rs_ex),                   // ID级rs寄存器号
    .rt_ex(rt_ex),                   // ID级rt寄存器号
    .rt_mem(rt_mem),                 // EX级rt寄存器号（lw指令的目标寄存器）
    .s_gpr_data_write_mem(s_gpr_data_write_mem),     // EX级寄存器写数据选择
    .reg_write_mem(reg_write_mem),                   // EX级寄存器写使能
    .is_i_type(s_b == 1'b0) // ID级指令是否为I型指令
);
endmodule