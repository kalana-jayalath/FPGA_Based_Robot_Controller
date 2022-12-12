module Control_Module( 		Main_Clk,                      //Internal clock from clock gen_1 
									
								Reset,                    //reset signal from the FPGA board push button
								
								Bus_Req,                  //requesting a new byte from the micro controller
								Bus_Ack,
								Data_Bus,
								Buffer_Data_Out,
								Interpolation_Request,
								Segment_Finished,
								interpolation_Started,
								
								Reg_Sel,
								FIFO_WR,
								FIFO_RD,
								FIFO_WR_Address,
								FIFO_RD_Address,
								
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
								Positive_Overflow_Flg,
								Pulse,
								
								                         //remove this block after debugging ??????????
								State_Indicator,
								led1,
								led2,
								led3,
								led4,
								led5,
								led6,
								led7,
								Ready
								
								);
								

	parameter FIFO_Address_Width = 8;
	parameter WIDTH              = 16 ;
	
	
	input Main_Clk;
	input Reset;
	input Bus_Ack;
	input [7:0] Data_Bus;
	input	Negative_Overflow_Flg;  
	input	Positive_Overflow_Flg;
	input Interpolation_Request;
	
	
	output  [79:0] Buffer_Data_Out;
	
	
	output Bus_Req;
	output  FIFO_WR;
	output  FIFO_RD;
	output  [(FIFO_Address_Width-1):0]FIFO_WR_Address;
	output  [(FIFO_Address_Width-1):0]FIFO_RD_Address;
	output Segment_Finished;
	output interpolation_Started;
	
	output [2:0] Reg_Sel;
	output Jerk_RD;
	output Jerk_WR;
	output	Acc_RD;
	output	Acc_WR;
	output	Vel_RD;
	output	Vel_WR;
	output	Pos_RD;
	output	Pos_WR;
	output	Inc_RD;
	output	Dec_RD;
								
	
	output	Pulse;
	
	
	                        //remove this block after debugging ??????????
	output 					State_Indicator;
	output							led1;
	output							led2;
	output							led3;
	output							led4;
	output							led5;
	output							led6;
	output							led7;
	output							Ready;
	
	wire  Clk;
	wire	Byte_WR;
	wire  Ten_Bytes_RD;
	wire	[3:0] Write_Address;
	wire  [0: ( WIDTH-1)] Time_Data;
								
	
	Clock_Gen_FIFO   FIFO_Clock
						 (
								.Reset(Reset),
								.Clock_50MHz_In(Main_Clk),
								.Clk_Out(Clk)
						 );
	
	
	FIFO_FSM        FIFO_Controller
						(	
								.Clk(Main_Clk),                      
								
								.Reset(Reset),                    
								
								.Bus_Req(Bus_Req),                  
								.Bus_Ack(Bus_Ack),                  
								.Start_Interpolation(Interpolation_Request),           
								.Segment_Finished(Segment_Finished),        
								.interpolation_Started(interpolation_Started),
								
								.Byte_WR(Byte_WR),                   
								.Ten_Bytes_RD(Ten_Bytes_RD),             
								.Byte_Counter(Write_Address),
								
								
								.FIFO_WR(FIFO_WR),          			
								.FIFO_RD(FIFO_RD), 
								.FIFO_RD_Address(FIFO_RD_Address),
								.FIFO_WR_Address(FIFO_WR_Address),
								.Time_Data(Time_Data),
								
								.Reg_Sel(Reg_Sel),
								.Jerk_RD(Jerk_RD),
								.Jerk_WR(Jerk_WR),
								.Acc_RD (Acc_RD),
								.Acc_WR (Acc_WR),
								.Vel_RD (Vel_RD),
								.Vel_WR (Vel_WR),
								.Pos_RD (Pos_RD),
								.Pos_WR (Pos_WR),
								.Inc_RD (Inc_RD),
								.Dec_RD (Dec_RD),
								
								.Negative_Overflow_Flg (Negative_Overflow_Flg),   
								.Positive_Overflow_Flg (Positive_Overflow_Flg),
								.Pulse (Pulse),
								                
//
//								
//								FIFO_Data_Valid,          
//								Interpol_Finished ,        
								
								                         //remove this block after debugging ??????????
								.State_Indicator(State_Indicator),
								.led1(led1),
								.led2(led2),
								.led3(led3),
								.led4(led4),
								.led5(led5),
								.led6(led6),
								.led7(led7),
								.Ready(Ready)
								
							);
							
	Reg_80bit		Input_Buffer
							(		.Clk(Main_Clk),        
									.Reset(Reset),
									.Data_In(Data_Bus),
									.Write_Address(Write_Address),
									.Byte_WR(Byte_WR),          
									.Ten_Bytes_RD(Ten_Bytes_RD),        
									.Data_Out( Buffer_Data_Out)             
							);
							
	FIFO_16bit    Time_FIFO
									(
									 .Data_In (Buffer_Data_Out[79:64]),
									 .Data_Out(Time_Data),
									 
									 .FIFO_RD(FIFO_RD), 
									 .FIFO_WR(FIFO_WR),
									 .RD_Address(FIFO_RD_Address),
									 .WR_Address(FIFO_WR_Address)
									 
									 
									); 
					
							
								

endmodule