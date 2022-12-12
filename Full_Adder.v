/******************************************
		Author       : M.W.K.S.Jayalath              
	   Company      : L.E.Robotics (Pvt.)Ltd.       
	   Date Created : 2022/03/04
		Description	 : register to store acceleration 
							and position values
		
******************************************/


//******************************************************************************
//  Add comments and description
//  **maintain the flow of coding style
//  
//  
//******************************************************************************

module Full_Adder 
		(
			A_In,
			B_In,
			C_In,
			Sum_Out,			
			Carry_Out
		);
		

	
//--------------------------------------------------------------------------------
// I/O Signal declaration
//--------------------------------------------------------------------------------

	input A_In;
	input B_In;
	input C_In;
	
	output Sum_Out;
	output Carry_Out;

//--------------------------------------------------------------------------------
// Implementation
//-------------------------------------------------------------------------------- 


assign Sum_Out		= (~C_In&~A_In &B_In) + (~C_In&A_In&~B_In) + (C_In&~A_In&~B_In) + (C_In&A_In&B_In);
assign Carry_Out	= (A_In & B_In) + (C_In&A_In) + (C_In&B_In);



endmodule