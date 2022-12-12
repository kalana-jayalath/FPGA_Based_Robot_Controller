//****************************************
//	
//	Author 	: M.W.K.S.Jayalath 
//	Company	: L.E. Robotics
// Date Created : 2022/03/04
//
//****************************************

//**********************************************************************
// 
// 16-bit adder created using 16 full adders
// Adder should be addopt according to the register width 
//
//**********************************************************************

module Adder_16bit 
		(
			A_In,
			B_In,
			C_In,
			Sum_Out,			
			Carry_Out
		);
		
//----------------------------------------------------------------------------
// Parameters
//----------------------------------------------------------------------------		

	parameter _Input_Width = 16; // _Input_Width should be equal to _Reg_Width
										  // in Register_Module
 
//----------------------------------------------------------------------------
// I/O Signal
//----------------------------------------------------------------------------

	input [_Input_Width - 1:0]	A_In;
	input [_Input_Width - 1:0] B_In;
	input C_In;
	
	output [_Input_Width - 1:0] Sum_Out;
	output Carry_Out;

//----------------------------------------------------------------------------
// Regs and wires
//---------------------------------------------------------------------------- 

	wire cout0;
	wire cout1;
	wire cout2;
	wire cout3;
	wire cout4;
	wire cout5;
	wire cout6;
	wire cout7;
	wire cout8;
	wire cout9;
	wire cout10;
	wire cout11;
	wire cout12;
	wire cout13;
	wire cout14; 
	wire cout15;
	

//----------------------------------------------------------------------------
// Port Mapping
//---------------------------------------------------------------------------- 

	Full_Adder full_adder0
				(
					.A_In(A_In[0]),
					.B_In(B_In[0]),
					.C_In(C_In),
					.Sum_Out(Sum_Out[0]),			
					.Carry_Out(cout0)
				);
				
	Full_Adder full_adder1
				(
					.A_In(A_In[1]),
					.B_In(B_In[1]),
					.C_In(cout0),
					.Sum_Out(Sum_Out[1]),			
					.Carry_Out(cout1)
				);				

	Full_Adder full_adder2
				(
					.A_In(A_In[2]),
					.B_In(B_In[2]),
					.C_In(cout1),
					.Sum_Out(Sum_Out[2]),			
					.Carry_Out(cout2)
				);	
				
	Full_Adder full_adder3
				(
					.A_In(A_In[3]),
					.B_In(B_In[3]),
					.C_In(cout2),
					.Sum_Out(Sum_Out[3]),			
					.Carry_Out(cout3)
				);					

	Full_Adder full_adder4
				(
					.A_In(A_In[4]),
					.B_In(B_In[4]),
					.C_In(cout3),
					.Sum_Out(Sum_Out[4]),			
					.Carry_Out(cout4)
				);	

	Full_Adder full_adder5
				(
					.A_In(A_In[5]),
					.B_In(B_In[5]),
					.C_In(cout4),
					.Sum_Out(Sum_Out[5]),			
					.Carry_Out(cout5)
				);	

	Full_Adder full_adder6
				(
					.A_In(A_In[6]),
					.B_In(B_In[6]),
					.C_In(cout5),
					.Sum_Out(Sum_Out[6]),			
					.Carry_Out(cout6)
				);		
	
	Full_Adder full_adder7
				(
					.A_In(A_In[7]),
					.B_In(B_In[7]),
					.C_In(cout6),
					.Sum_Out(Sum_Out[7]),			
					.Carry_Out(cout7)
				);	
			
	Full_Adder full_adder8
				(
					.A_In(A_In[8]),
					.B_In(B_In[8]),
					.C_In(cout7),
					.Sum_Out(Sum_Out[8]),			
					.Carry_Out(cout8)
				);	
				
	Full_Adder full_adder9
				(
					.A_In(A_In[9]),
					.B_In(B_In[9]),
					.C_In(cout8),
					.Sum_Out(Sum_Out[9]),			
					.Carry_Out(cout9)
				);	
		
	Full_Adder full_adder10
				(
					.A_In(A_In[10]),
					.B_In(B_In[10]),
					.C_In(cout9),
					.Sum_Out(Sum_Out[10]),			
					.Carry_Out(cout10)
				);	

	Full_Adder full_adder11
				(
					.A_In(A_In[11]),
					.B_In(B_In[11]),
					.C_In(cout10),
					.Sum_Out(Sum_Out[11]),			
					.Carry_Out(cout11)
				);		
	Full_Adder full_adder12
				(
					.A_In(A_In[12]),
					.B_In(B_In[12]),
					.C_In(cout11),
					.Sum_Out(Sum_Out[12]),			
					.Carry_Out(cout12)
				);					
				
	Full_Adder full_adder13
				(
					.A_In(A_In[13]),
					.B_In(B_In[13]),
					.C_In(cout12),
					.Sum_Out(Sum_Out[13]),			
					.Carry_Out(cout13)
				);					
				
	Full_Adder full_adder14
				(
					.A_In(A_In[14]),
					.B_In(B_In[14]),
					.C_In(cout13),
					.Sum_Out(Sum_Out[14]),			
					.Carry_Out(cout14)
				);					
				
	Full_Adder full_adder15
				(
					.A_In(A_In[15]),
					.B_In(B_In[15]),
					.C_In(cout14),
					.Sum_Out(Sum_Out[15]),			
					.Carry_Out(cout15)
				);					
								
							

//--------------------------------------------------------------------------------
// Implementation
//-------------------------------------------------------------------------------- 

	assign Carry_Out = cout15;


endmodule