//******************************************
//	Author  : M.W.K.S.Jayalath              
//	Company : L.E.Robotics (Pvt.)Ltd.       
//	Date Created : 2022/03/29              
//	                                        
//******************************************


//*******************************************************************************************************
// This code is implemented to design the behaviour of the register which holds 64 bit value.
// 
//*******************************************************************************************************

module Reg_64bit(Reg_In,        //input bus to the register
				clk,
				clr,
				Wr,            // write signal which enables the data intake to the register
				Reg_Out,			// output register
				Rd);       // enable signal which signals the register to output the data stored inside 
	
	
//---------------------------------------------
// Parameter Declaration
//---------------------------------------------		

	parameter n = 64;       // width of the data value that can be stored in the register. bus size depends on this
	
//--------------------------------------------- 
// Input Output Declaration
//--------------------------------------------- 	
	
	input      [n-1:0] Reg_In;
	input      clk, clr, Rd, Wr;
	output reg [n-1:0] Reg_Out;

//--------------------------------------------- 
// Register and Wire Declaration
//--------------------------------------------- 		
	
	reg [n-1:0]C;         //intermediate register which holds the input value. Wr signal writes into this register
	wire  Reg_Clk;
//---------------------------------------------
// Initialization and continuous assignments
//---------------------------------------------	
	
	assign Reg_Clk = clk ;	
	initial begin
			 C       =  64'h0000000000000000;
			 Reg_Out =  64'h0000000000000000;
		end
		
//---------------------------------------------		
// Implementation
//---------------------------------------------

	always@(negedge clr or negedge Reg_Clk )  //reset changed to negative edge and logic to zero
	begin
		if(clr ==1'b0)
		begin
			Reg_Out <=0;
			C       <=0;
		end
		else
			begin
				case({Rd ,Wr})
				
				2'b01:
					begin	      
						C      = Reg_In;
						//Reg_Out=Reg_In;
					end
				
				2'b10:
						Reg_Out= C;
				endcase		
						
			end
	end			
			
endmodule

/* INFO : Issue arised due to blocking and non blocking. within the always block. values came out two clock cycles late*/