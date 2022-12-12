//******************************************
//	Author  : M.W.K.S.Jayalath
//	Company : L.E.Robotics (Pvt.)Ltd.
//	Date Created : 2022/03/04
//	
//******************************************


//*******************************************************************************************************
// This code is implemented to design the behaviour of the multiplexer which selects the register outputs
// in to the adder input.
//*******************************************************************************************************

module Register_MUX

		( 	Clk,
			Mux_Jerk_In,   //Jerk values from FIFO coming from the secondary mux
			Mux_Acc_In,    //Current acceleration in the register
			Mux_Vel_In, 	//Current velocity in the register
			Mux_Pos_In, 	//current position in the register
			Mux_Dec_In,		//minus 1 to substract from the position in the register
			Mux_Inc_In,
			Mux_Sel_In,		//Input selection to the mux coming from the primary FSM
			Mux_Out );		//Output from the mux to the input bus of adder
			
			
//---------------------------------------------
// Parameter Declaration
//---------------------------------------------

	//bus size to take the inputs from each of the regs
	parameter REG_WIDTH1 = 64; 		//must be changed accordingly when the 64 bit values come
	parameter REG_WIDTH2 = 128;	      //must be 128 when 64 bit values come


//--------------------------------------------- 
// Input Output Declaration
//--------------------------------------------- 
	
	//Inputs
	input Clk;
	input [REG_WIDTH1 - 1:0] Mux_Jerk_In;
	input [REG_WIDTH1 - 1:0] Mux_Acc_In;
	input [REG_WIDTH1 - 1:0] Mux_Vel_In;
	input [REG_WIDTH1 - 1:0] Mux_Pos_In;
	input [REG_WIDTH1 - 1:0] Mux_Dec_In;   //-1 coming from the Reg_Sub
	input [REG_WIDTH1 - 1:0] Mux_Inc_In; 
	input [2:0]              Mux_Sel_In;   //control signal coming from the fsm to out put values of two registers at a time 

	
	// Outputs
	output reg[REG_WIDTH2 - 1:0] Mux_Out;
	//wire [REG_WIDTH2 - 1:0] Mux_Out;

//---------------------------------------------		
// Implementation
//---------------------------------------------	

	always @(posedge Clk  )
	begin     
		case(Mux_Sel_In)
		3'b001:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1] 	= Mux_Jerk_In;               //64'h0000100000000000;
				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Acc_In;
			end
			
		3'b010:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Acc_In;
				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Vel_In;
			end
			
		3'b011:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Vel_In;
				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Pos_In;
			end
			
		3'b100:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Dec_In;
			end
		
		3'b101:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Inc_In;
			end
		
		3'b110:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
				Mux_Out[REG_WIDTH1 - 1:0]				= 64'h0000000000000000;
			end
		default:
			begin
				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= 64'h0000000000000000;
				Mux_Out[REG_WIDTH1 - 1:0] 				= 64'h0000000000000000;
			end
		endcase	
	end
//	else if (Mux_Sel_In == 3'b010)
//			begin
//				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Acc_In;
//				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Vel_In;
//			end
//			
//	else if (Mux_Sel_In == 3'b011)
//			begin
//				Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Vel_In;
//				Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Pos_In;
//			end
//			
//	else if (Mux_Sel_In == 3'b100)
//		begin
//			Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//			Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Dec_In;
//		end
//		
//	else if (Mux_Sel_In == 3'b101)
//		begin
//			Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//			Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Inc_In;
//		end
//	else if (Mux_Sel_In == 3'b110)
//		begin
//			Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//			Mux_Out[REG_WIDTH1 - 1:0]				= 64'h0000000000000000;
//		end
//
//	else
//		begin
//			Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= 64'h0000000000000000;
//			Mux_Out[REG_WIDTH1 - 1:0] 				= 64'h0000000000000000;
//		end
//	always @(Mux_Sel_In )
//		begin                    // begin always
		
//			if (Mux_Sel_In == 3'b001) 
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1] 	= Mux_Jerk_In;               //64'h0000100000000000;
//					Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Acc_In;
//				end
//		
//		
//			else if (Mux_Sel_In == 3'b010)
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Acc_In;
//					Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Vel_In;
//				end
//		
//		
//			else if (Mux_Sel_In == 3'b011)
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Vel_In;
//					Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Pos_In;
//				end
//			
//			else if (Mux_Sel_In == 3'b100)
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//					Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Dec_In;
//				end
//				
//			else if (Mux_Sel_In == 3'b101)
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//					Mux_Out[REG_WIDTH1 - 1:0]				= Mux_Inc_In;
//				end
//			else if (Mux_Sel_In == 3'b110)
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= Mux_Pos_In;
//					Mux_Out[REG_WIDTH1 - 1:0]				= 64'h0000000000000000;
//				end
//
//			else
//				begin
//					Mux_Out[REG_WIDTH2 - 1:REG_WIDTH1]	= 64'h0000000000000000;
//					Mux_Out[REG_WIDTH1 - 1:0] 				= 64'h0000000000000000;
//				end
//		end                // end always
	
	
	
endmodule
