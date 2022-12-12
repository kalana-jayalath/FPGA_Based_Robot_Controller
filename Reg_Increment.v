//******************************************
//	Author  : M.W.K.S.Jayalath              
//	Company : L.E.Robotics (Pvt.)Ltd.       
//	Date Created : 2022/03/23              
//	                                        
//******************************************


//*******************************************************************************************************
// This code is implemented to design the behaviour of the register which outputs +1 or -1 vlalue.
// 
//*******************************************************************************************************


module Reg_Increment(  
					  Clk, 
					  Reset, 
					  Flag_In,            //when the posreg has a negative value it signals the reg sub to out positive 1
					  Reg_Out );
					  

//---------------------------------------------
// Parameter Declaration
//---------------------------------------------					  
					  
	
	                          
	parameter WIDTH  = 64;            //parameter to control the register and its i/o bus size
	

//--------------------------------------------- 
// Input Output Declaration
//--------------------------------------------- 	
	
	// Inputs
	input Reset, Clk,Flag_In ;

	// Outputs
	output [WIDTH -1  :0]Reg_Out;
	
//--------------------------------------------- 
// Register and Wire Declaration
//--------------------------------------------- 	
	
	reg [WIDTH -1 :0] Reg_Out;
	reg [WIDTH -1 :0] Reg_Unit;
	wire read_clk;
	
//---------------------------------------------
// Initialization and continuous assignments
//---------------------------------------------
	
	initial begin
			Reg_Out   = 64'h00000000;
		end
	
//---------------------------------------------		
// Implementation
//-----------------------------------------------
	
	
	assign read_clk  = Clk ;
		
	always@(Reset or read_clk or Flag_In )
		begin				                           // begin always
			if(Reset == 1'b0)
				begin
					Reg_Out   = 64'h0000000000000000;    //must change according to the data width 
				end
			else
				begin
					case( Flag_In)
						1'b1:
							begin
								Reg_Out   = 64'h0001000000000000;
							end
						1'b0:
							begin
								Reg_Out   = 64'h0000000000000000;
							end 
					endcase
				end                                 //end always
      end 
endmodule