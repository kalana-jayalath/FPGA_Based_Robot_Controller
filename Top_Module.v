module Top_Module
						(
							Clk,
							Reset,                    //reset signal from the FPGA board push button
								
							Bus_Req,                  //requesting a new byte from the micro controller
							Bus_Ack,
							Data_Bus,
							
							Interpolation_Request,
							Segment_Finished,
							interpolation_Started,
							
							Pulse,
							
							led1,
							led2,
							led3,
							led4,
							led5,
							led6,
							led7,
							Ready
								
							
						);
						
	input Clk;
	input	Reset;                    
								
	
	input			Bus_Ack;
	input	[7:0]	Data_Bus;
	
	input Interpolation_Request;
	
	output Bus_Req; 
	output Segment_Finished;
	output interpolation_Started;
	output Pulse;
	output led1, led2, led3, led4, led5, led6, led7, Ready;
	
	wire [79:0] Buffer_Data_Out;
	wire FIFO_WR;         			//to make the FIFO store the new jerk and time value
	wire FIFO_RD;          			//to make the FIFO output the next jerk and time value
	wire [7:0]FIFO_RD_Address;
	wire [7:0]FIFO_WR_Address;
	
	wire  [2:0] Reg_Sel;
	wire  Jerk_RD;
	wire	Jerk_WR;
	wire	Acc_RD;
	wire	Acc_WR;
	wire	Vel_RD;
	wire	Vel_WR;
	wire	Pos_RD;
	wire	Pos_WR;
	wire	Inc_RD;
	wire	Dec_RD;
								
	wire	Negative_Overflow_Flg;   
	wire	Positive_Overflow_Flg;
	


	Control_Module       Control_Module
						( 		.Main_Clk(Clk),                      //Internal clock from clock gen_1 
								.Reset   (Reset),                    //reset signal from the FPGA board push button
								
								.Bus_Req (Bus_Req),                  //requesting a new byte from the micro controller
								.Bus_Ack (Bus_Ack),
								.Data_Bus(Data_Bus),
								.Buffer_Data_Out(Buffer_Data_Out),
								
								.Interpolation_Request (Interpolation_Request),
								.Segment_Finished (Segment_Finished),
								.interpolation_Started (interpolation_Started),
								
								.FIFO_WR (FIFO_WR),
								.FIFO_RD (FIFO_RD),
								.FIFO_WR_Address (FIFO_WR_Address),
								.FIFO_RD_Address (FIFO_RD_Address),
								
								.Reg_Sel (Reg_Sel),
								.Jerk_RD (Jerk_RD),
								.Jerk_WR (Jerk_WR),
								.Acc_RD  (Acc_RD),
								.Acc_WR  (Acc_WR),
								.Vel_RD  (Vel_RD),
								.Vel_WR  (Vel_WR),
								.Pos_RD  (Pos_RD),
								.Pos_WR  (Pos_WR),
								.Inc_RD  (Inc_RD),
								.Dec_RD  (Dec_RD),
								
								.Negative_Overflow_Flg (Negative_Overflow_Flg),   
								.Positive_Overflow_Flg (Positive_Overflow_Flg),
								.Pulse (Pulse),
								
								                         //remove this block after debugging ??????????
								//State_Indicator,
								.led1(led1),
								.led2(led2),
								.led3(led3),
								.led4(led4),
								.led5(led5),
								.led6(led6),
								.led7(led7),
								.Ready(Ready)
								
								);
								
	Data_Path          Data_Path
						(
							.Clk  (Clk),
							.Reset(Reset),
							
							.FIFO_WR (FIFO_WR),          			//to make the FIFO store the new jerk and time value
							.FIFO_RD (FIFO_RD),          			//to make the FIFO output the next jerk and time value
							.FIFO_RD_Address (FIFO_RD_Address),
							.FIFO_WR_Address (FIFO_WR_Address),
							
							.Jerk_Data (Buffer_Data_Out[63:0]),
							
							.Reg_Sel(Reg_Sel),
							.Jerk_RD (Jerk_RD),
							.Jerk_WR (Jerk_WR),
							.Acc_RD  (Acc_RD),
							.Acc_WR  (Acc_WR),
							.Vel_RD  (Vel_RD),
							.Vel_WR  (Vel_WR),
							.Pos_RD  (Pos_RD),
							.Pos_WR  (Pos_WR),
							.Inc_RD  (Inc_RD),
							.Dec_RD  (Dec_RD),
							
							.Negative_Overflow_Flg (Negative_Overflow_Flg),   
							.Positive_Overflow_Flg (Positive_Overflow_Flg)
						);

endmodule