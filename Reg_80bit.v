//******************************************
//	Author  : M.W.K.S.Jayalath              
//	Company : L.E.Robotics (Pvt.)Ltd.       
//	Date Created : 2022/04/08              
//	                                        
//******************************************

//*******************************************************************************************************
// This code is implemented to design the behaviour of the 80-bit register which holds single line of data
// equivalent to 10 lines of microcontroller data
//*******************************************************************************************************


module Reg_80bit(		Clk,        
							Reset,
							Data_In,
							Write_Address,
							Byte_WR,          //this is to enable the register to store the data in the input bus        
							Ten_Bytes_RD,        //when the mem full signal is sent to the fsm , it will input the signal to ld the fifo
							Data_Out             //80 bit out put bus line , this will be divied into 64 bit and 16 bit busses
							);     //when the full length of the register is beign updated this line will be high

//---------------------------------------	parameters
	parameter IN_WIDTH  = 8 ;
//---------------------------------------


//---------------------------------------inputs and outputs

	input                   Clk, Reset, Byte_WR, Ten_Bytes_RD;
	input  [IN_WIDTH -1 :0] Data_In;
	input  [3:0]            Write_Address;
	output reg [79:0]           Data_Out;  
	
	
//---------------------------------------


//---------------------------------------registers

	reg [7:0] Data_Store_0;
	reg [7:0] Data_Store_1;
	reg [7:0] Data_Store_2;
	reg [7:0] Data_Store_3;
	reg [7:0] Data_Store_4;
	reg [7:0] Data_Store_5;
	reg [7:0] Data_Store_6;
	reg [7:0] Data_Store_7;
	reg [7:0] Data_Store_8;
	reg [7:0] Data_Store_9;
	reg [9:0] Counter;       
	
	
	wire [79:0] Reg_Data  ;
	assign Reg_Data  = { Data_Store_0 ,Data_Store_1, Data_Store_2 ,Data_Store_3 ,Data_Store_4, Data_Store_5, Data_Store_6, Data_Store_7, Data_Store_8, Data_Store_9} ;
	
//---------------------------------------


//---------------------------------------initialization
	initial 
	begin	
		
		Data_Store_0 = 8'h0;
		Data_Store_1 = 8'h0;
		Data_Store_2 = 8'h0;
		Data_Store_3 = 8'h0;
		Data_Store_4 = 8'h0;
		Data_Store_5 = 8'h0;
		Data_Store_6 = 8'h0;
		Data_Store_7 = 8'h0;
		Data_Store_8 = 8'h0;
		Data_Store_9 = 8'h0;
	
	end
//---------------------------------------


//---------------------------------------implementation
            
	
	always @ (negedge Byte_WR)
	begin
		
		if(( Write_Address == 0) )
		begin
			Data_Store_0 = Data_In;
			
		end
		
		if(( Write_Address == 1))
		begin
			Data_Store_1 = Data_In;
			
		end
		
		if(( Write_Address == 2) )
		begin
			Data_Store_2 = Data_In;
			
		end
		
		if(( Write_Address == 3))
		begin
			Data_Store_3 = Data_In;
			
		end
		
		if(( Write_Address == 4) )
		begin
			Data_Store_4 = Data_In;
			
		end
		
		if(( Write_Address == 5))
		begin
			Data_Store_5 = Data_In;
			
		end
		
		if(( Write_Address == 6) )
		begin
			Data_Store_6 = Data_In;
			
		end
		
		if(( Write_Address == 7))
		begin
			Data_Store_7 = Data_In;
			
		end
		
		if(( Write_Address == 8) )
		begin
			Data_Store_8 = Data_In;
			
		end
		
		if(( Write_Address == 9) )
		begin
			Data_Store_9 = Data_In;
			
		end
	end	
		
		
	always @ ( posedge Ten_Bytes_RD )	
	begin
		Data_Out = Reg_Data;
	end
	
endmodule
