module Data_Path
						(
							Clk,
							Reset,
							
							FIFO_WR,          			//to make the FIFO store the new jerk and time value
							FIFO_RD,          			//to make the FIFO output the next jerk and time value
							FIFO_RD_Address,
							FIFO_WR_Address,
							
							Jerk_Data,
							
							Reg_Sel,
							Jerk_RD,
							Jerk_WR,
							Acc_RD,
							Acc_WR,
							Vel_RD,
							Vel_WR,
							Pos_RD,
							Pos_WR,
							Inc_RD,
							Dec_RD,
							
							Negative_Overflow_Flg,   
							Positive_Overflow_Flg
						);
	
	parameter Reg_Width = 64;
	
	input Clk;
	input Reset;
	input [63:0] Jerk_Data;
	input FIFO_WR;          			//to make the FIFO store the new jerk and time value
	input	FIFO_RD;          			//to make the FIFO output the next jerk and time value
	input	[7:0]FIFO_RD_Address;
	input	[7:0]FIFO_WR_Address;
							
	input [2:0] Reg_Sel;
	input	Jerk_RD;
	input Jerk_WR;
	input	Acc_RD;
	input	Acc_WR;
	input	Vel_RD;
	input	Vel_WR;
	input	Pos_RD;
	input Pos_WR;
	input	Inc_RD;
	input	Dec_RD;
							
	output	Negative_Overflow_Flg;   
	output	Positive_Overflow_Flg;
	
	wire [(Reg_Width-1):0]		Mux_Jerk_In;  
	wire [(Reg_Width-1):0]		Mux_Acc_In;   
	wire [(Reg_Width-1):0]		Mux_Vel_In; 	
	wire [(Reg_Width-1):0]		Mux_Pos_In; 	
	wire [(Reg_Width-1):0]		Mux_Dec_In;
	wire [(Reg_Width-1):0]		Mux_Inc_In;
	wire [(Reg_Width-1):0]     Jerk_FIFO_Dataout;
	wire [(2*(Reg_Width)-1):0] Mux_Output_Bus;
	wire [(Reg_Width-1):0]     Adder_Output_Bus;

	FIFO_64bit		Jerk_FIFO
						(	
						 .Data_In (Jerk_Data),
						 .Data_Out(Jerk_FIFO_Dataout),  
						 
						 .FIFO_RD (FIFO_RD), 
                   .FIFO_WR (FIFO_WR),
						 .RD_Address (FIFO_RD_Address),
						 .WR_Address	(FIFO_WR_Address)			 
						); 
						
	Reg_64bit		Jerk_Register
						(
						.Reg_In (Jerk_FIFO_Dataout),        
						.clk (Clk),
						.clr (Reset),
						.Wr (Jerk_WR),            
						.Reg_Out ( Mux_Jerk_In),			
						.Rd (Jerk_RD)
						); 
				
	Reg_64bit     Acceleration_Register
						(
						.Reg_In (Adder_Output_Bus),        
						.clk (Clk),
						.clr (Reset),
						.Wr  (Acc_WR),            
						.Reg_Out (Mux_Acc_In),			
						.Rd  (Acc_RD)
						); 
	
	Reg_64bit		Velocity_Register
						(
						.Reg_In (Adder_Output_Bus),        
						.clk (Clk),
						.clr (Reset),
						.Wr  (Vel_WR),            
						.Reg_Out (Mux_Vel_In),			
						.Rd (Vel_RD)
						); 
				
	Reg_Pos			Position_Register
						(
						.Reg_In (Adder_Output_Bus),         
						.clk (Clk),
						.clr (Reset),
						.Wr  (Pos_WR),             
						.Reg_Out (Mux_Pos_In),			 
						.Rd  (Pos_RD),         
						.Negative_Overflow_Flg (Negative_Overflow_Flg),   
						.Positive_Overflow_Flg (Positive_Overflow_Flg) 
						);
			
	Reg_Increment Increment_Register
						(
							.Clk (Clk), 
						  .Reset(Reset), 
						  .Flag_In (Inc_RD),            
						  .Reg_Out (Mux_Inc_In)
						  );	

	Reg_Decrement Decrement_Register
						(
							.Clk (Clk), 
						  .Reset(Reset), 
						  .Flag_In (Dec_RD),            
						  .Reg_Out (Mux_Dec_In)
						  );	
						  
	Register_MUX  Multiplexer
	
						( 	.Clk(Clk),
							.Mux_Jerk_In(Mux_Jerk_In),   
							.Mux_Acc_In (Mux_Acc_In),    
							.Mux_Vel_In (Mux_Vel_In), 	
							.Mux_Pos_In (Mux_Pos_In), 	
							.Mux_Dec_In (Mux_Dec_In),
							.Mux_Inc_In (Mux_Inc_In),
							.Mux_Sel_In (Reg_Sel),		
							.Mux_Out (Mux_Output_Bus) 
							);		
						  
			
	Adder_64bit  	Adder
						(
						.A_IN (Mux_Output_Bus[127:64]),
						.B_IN  (Mux_Output_Bus[63:0]),
						.SUM_OUT (Adder_Output_Bus)
						//.CARRY_OUT
						);


endmodule
