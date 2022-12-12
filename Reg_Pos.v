//*******************************************************************************************************
// This code is implemented to design the behaviour of the register which holdes 
// position values.and it issues flag signals to the FSM1 by considering the last 16 bits of the data stream
//*******************************************************************************************************


module Reg_Pos(Reg_In,         //input bus to the register
					clk,
					clr,
					Wr,             // write signal which enables the data intake to the register
					Reg_Out,			 // output register
					Rd,         // enable signal which signals the register to output the data stored inside
					Negative_Overflow_Flg,   //output a flag to the fsm when the stored value is a negative value.
					Positive_Overflow_Flg ); //flag to signal the FSM the requirement of a pulse 
					  

//---------------------------------------------
// Parameter Declaration
//---------------------------------------------					  
					  
	
	//parameter to control the register and its i/o bus size
	parameter n = 64;
	

//--------------------------------------------- 
// Input Output Declaration
//--------------------------------------------- 	
	
	// Inputs
	input [n-1:0] Reg_In;
	input clk, clr, Rd, Wr;

	// Outputs
	output reg [n-1:0]Reg_Out;
	output     Positive_Overflow_Flg, Negative_Overflow_Flg;

//--------------------------------------------- 
// Register and Wire Declaration
//--------------------------------------------- 	
	
	reg [n-1:0]C;
	reg Positive_Overflow_Flg,Negative_Overflow_Flg ;
//---------------------------------------------
// Initialization and continuous assignments
//---------------------------------------------
   
	initial begin
			 C            = 64'h0000000000000000;
			 Reg_Out      = 64'h0000000000000000;
			 Positive_Overflow_Flg =  1'b0;
			 Negative_Overflow_Flg =  1'b0;
		end
	
//---------------------------------------------		
// Implementation
//---------------------------------------------	
	
                                           
	always@(negedge clr or posedge Wr or posedge Rd)  //reset changed to negative edge and logic to zero
		if(clr ==1'b0)
		begin
			Reg_Out =0;
			C     =0; 
			Negative_Overflow_Flg     = 1'b1;
			Positive_Overflow_Flg     = 1'b0;
		end
		else
			begin
				case({Rd ,Wr})
				2'b01:
					begin
						C = Reg_In;
						
											
						if(Reg_In[63:48]!=16'b0000000000000000 && Reg_In[63]==1'b1 )
							begin
								Negative_Overflow_Flg     = 1'b1;
								Positive_Overflow_Flg     = 1'b0;
							end
						else  if(Reg_In[63:48]!=16'b0000000000000000 & Reg_In[63]==1'b0)
							begin
								Negative_Overflow_Flg     = 1'b0;
								Positive_Overflow_Flg     = 1'b1;
							end
						else
							begin
								Negative_Overflow_Flg     = 1'b0;
								Positive_Overflow_Flg     = 1'b0;
							end
					end
				
				2'b10:
					begin
						Reg_Out               = C;
					//	Negative_Overflow_Flg = 1'b0;
					//	Positive_Overflow_Flg     = 1'b0;           
					end
				
//				default:
//					begin
//						Reg_Out               = 64'h0000000000000000;
//						C                    = 64'h0000000000000000;
//						Negative_Overflow_Flg     = 1'b0;
//						Positive_Overflow_Flg     = 1'b0;
//					end
				endcase	
				
				
			end
endmodule

		