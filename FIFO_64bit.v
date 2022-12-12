//******************************************
//	Author  : M.W.K.S.Jayalath              
//	Company : L.E.Robotics (Pvt.)Ltd.       
//	Date Created : 2022/04/18              
//	                                        
//******************************************

//*******************************************************************************************************
// This code is implemented to design the behaviour of the fifo buffer which holds the Jerk values.
//*******************************************************************************************************



module FIFO_64bit (	
						 Data_In,
						 Data_Out,
						 
						 FIFO_RD, 
                   FIFO_WR,
						 RD_Address,
						 WR_Address
						 
						 
						); 
					
//------------------------------------------------parameters
	
	parameter FIFO_DEPTH = 200;               //must be same as value used in FIFO_FSM
	parameter WIDTH   = 64 ;
	parameter FIFO_Address_Width = 8;         //must have sufficient address space to cover the FIFO depth
	

//------------------------------------------------Inputs and outputs
	
	
	input  FIFO_RD, FIFO_WR; 
	input  [WIDTH-1:0]      Data_In;
	input  [0 : (FIFO_Address_Width-1)]RD_Address, WR_Address;
	
	output reg [WIDTH-1:0] Data_Out;


//------------------------------------------------ Block memory
	
	reg [WIDTH-1:0] JERK_FIFO[0:(FIFO_DEPTH-1)];           //to satrt with number 1 place

		
	always@( posedge FIFO_WR)
	begin
		JERK_FIFO[WR_Address] <= Data_In;
	end
	
	always@( posedge FIFO_RD)
	begin
		Data_Out <= JERK_FIFO[RD_Address] ;
	end
	
	
endmodule
