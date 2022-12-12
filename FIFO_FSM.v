module FIFO_FSM (	
								Clk,                      //Internal clock from clock gen_1 
								
								Reset,                    //reset signal from the FPGA board push button
								
								Bus_Req,                  //requesting a new byte from the micro controller
								Bus_Ack,                  //acknowledge signal sent from the micro controller after sending a data byte
								Start_Interpolation,           //External start signal given by the micro controller
								Segment_Finished,         //end of segment signal given to the micro controller
								interpolation_Started,
								
								Byte_WR,                  // Write data byte coming from the micro controller to REG80 store  
								Ten_Bytes_RD,             //Read the REG80 to store in the FIFO
								Byte_Counter,
								
								FIFO_WR,          			//to make the FIFO store the new jerk and time value
								FIFO_RD,          			//to make the FIFO output the next jerk and time value
								FIFO_RD_Address,
								FIFO_WR_Address,
								
								
								Time_Data,
								
								FIFO_Data_Valid,          //to activate both the counter and the primary fsm
								
								Reg_Sel,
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
							
							
	/* signal convetion - signals from the uc are active low signals. signals used to communicate within the fpga module are
		active high signals. */
							
	input Clk;
	input Reset;
	input Bus_Ack;
	input Start_Interpolation;
	
	
	input [15:0] Time_Data;
	input Negative_Overflow_Flg;  
	input Positive_Overflow_Flg;
	
	
	
	output reg Bus_Req;
	output reg FIFO_Data_Valid;
	
	output reg Segment_Finished;
	output reg interpolation_Started;
	
	output reg FIFO_RD;
	output reg FIFO_WR;
	
	output reg Byte_WR;
	output reg Ten_Bytes_RD;
	output reg [3:0 ] Byte_Counter;
	
	output reg [2:0] Reg_Sel;
	output reg Jerk_RD;
	output reg Jerk_WR;
	output reg Acc_RD;
	output reg Acc_WR;
	output reg Vel_RD;
	output reg Vel_WR;
	output reg Pos_RD;
	output reg Pos_WR;
	output reg Inc_RD;
	output reg Dec_RD;
	output reg Pulse;
	
	output reg State_Indicator;
	output reg led1, led2, led3, led4, led5, led6, led7, Ready;
	
	
	parameter Byte_Count_Limit = 4'h0A;
	parameter FIFO_Address_Width = 8;         //must have sufficient address space to cover the FIFO depth
	parameter FIFO_DEPTH = 200;               //was kept at 2in milestone3            
	
	reg [4 :0] State;
	reg [10:0] powerup_counter;
	reg [15:0] interpolation_time_counter;
	output reg [0 :(FIFO_Address_Width-1)] FIFO_RD_Address;
	output reg [0 :(FIFO_Address_Width-1)] FIFO_WR_Address;
	
	reg Interpol_Finished;
	reg [0: (FIFO_Address_Width-1)] FIFO_Capacity;
	reg FIFO_Empty;
	reg FIFO_Full;
	reg Increment_Byte_Counter;
	reg Increment_FIFO_Capacity;
	reg Decrement_FIFO_Capacity;
	
	parameter state0 = 5'b00000;
	parameter state1 = 5'b00001;
	parameter state2 = 5'b00010;
	parameter state3 = 5'b00011;
	parameter state4 = 5'b00100;
	parameter state5 = 5'b00101;
	parameter state6 = 5'b00110;
	parameter state7 = 5'b00111;
	parameter state8 = 5'b01000;
	parameter state9 = 5'b01001;
	parameter state10= 5'b01010;
	parameter state11= 5'b01011;
	
	parameter state11A = 5'b10011;
	parameter state11B = 5'b10100;
	parameter state11C = 5'b10101;
	parameter state11D = 5'b10110;
	parameter state11E = 5'b10111;
	parameter state11F = 5'b11000;
	parameter state11G = 5'b11001;
	parameter state11H = 5'b11010;
	parameter state11I = 5'b11011;
	parameter state11J = 5'b11100;
	
	parameter state12= 5'b01100;
	parameter state13= 5'b01101;
	parameter state14= 5'b01110;
	parameter state15= 5'b01111;
	parameter state16= 5'b10000;
	parameter state17= 5'b10001;
	parameter state18= 5'b10010;
	parameter power_up = 5'b11111;
	
	
	
	
	initial 
		begin
			State       <= power_up;
			powerup_counter     <= 0; 
			Byte_Counter<= 0;
			State_Indicator <= 1'b1;
			FIFO_RD_Address <= 8'h00;
			FIFO_WR_Address <= 8'h00;
			FIFO_Capacity   <= 8'h00;
			FIFO_Empty      <=1'b0;
			FIFO_Full       <=1'b0;
			Pulse           <=1'b0;
			interpolation_Started <= 1'b1;
		end

	always @( posedge Clk)
	begin
		if(State == state11 )
		begin
			if(interpolation_time_counter >0 )
			begin
				interpolation_time_counter = interpolation_time_counter - 16'h01;
			end
		end
		
		if(State == state9)
		begin
			interpolation_time_counter = Time_Data;
		end
	end

	
	always @(posedge Clk )
	begin
		
		
		if(Reset ==1'b0) 
			begin
				//State  <= power_up;
				powerup_counter <= 0;
				
			end	
		
		else
		begin	
			
			if(State == power_up)
			begin
				
				if(powerup_counter < 10)
				begin
					powerup_counter <= powerup_counter+1'b1;
				end
				
				else
				begin
					powerup_counter <= 0;
					State  <= state0;
				end
			end
			
			if(State == state0 )
			begin
				State <= state1;
			end
				
			if(State == state1 ) 
			begin
				if((FIFO_Full == 1'b0))
				begin
					State <= state2;
				end
				else if(Start_Interpolation == 1'b0) 
				begin
					State <= state9;	
				end
				else
				begin
					State <= state1;
				end
			end
							
						
			if((State == state2 ))
			begin
				
				if(Bus_Ack == 1'b1)
				begin
					State <= state3;
				end
				else
				begin
					State <= state2;
				end
			end
									
			if(State == state3)
			begin
				
				if(Start_Interpolation == 1'b0) 
				begin
					//if(Byte_Counter == 4'h00)
					//begin
						State <= state9;
					//end
					/*else
					begin
						if(Bus_Ack == 1'b0)
						begin
							State <= state4;
						end
					end*/
					
				end
				
				else if(Bus_Ack == 1'b0)
				begin
					State <= state4;
				end
				
				/*else
				begin
					State <= state3;
				end*/
			end
			
			if(State == state4 )
			begin
				if(Bus_Ack == 1'b1)
				begin
					State <= state5;      
				end
				else
				begin
					State <= state4;
				end
			end	
			
			if((State == state5))
			begin
				State <= state6;
			end
			
			if((State == state6))
			begin
				State <= state7;
			end
			
			if(State == state7 )
			begin
				if(Byte_Counter == Byte_Count_Limit)
				begin
					State <= state8;      
				end
				else
				begin
					State <= state3;
				end
			end
			
			if((State == state8))
			begin
				State <= state15;
			end
			
			if((State == state9))
			begin
				State <= state10;
			end
			
			if((State == state10))
			begin
				State <= state11;
			end
			
			if((State == state11))
			begin
				if(Interpol_Finished == 1'b1)
				begin
				State <= state12;
				end
				else
				begin
				State <= state11A;
				end
			end

			if((State == state11A))
			begin
				State <= state11B;
			end
			
			if((State == state11B))
			begin
				State <= state11C;
			end
			
			if((State == state11C))
			begin
				State <= state11D;
			end
			
			if((State == state11D))
			begin
				State <= state11E;
			end
			
			if((State == state11E))
			begin
				State <= state11F;
			end
			
			if((State == state11F))
			begin
				if(Positive_Overflow_Flg == 1'b1)
				begin
					State <= state11G;
				end
				else
				begin
					if(Negative_Overflow_Flg == 1'b1)
					begin
						State <= state11H;
					end
					else
					begin
						State <= state11I;
					end
				end
			end
			
			
			if((State == state11G))
			begin
				State <= state11J;
			end
			
			if((State == state11H))
			begin
				State <= state11J;
			end
			
			if((State == state11I))
			begin
				State <= state11J;
			end
			
			if((State == state11J))
			begin
				State <= state11;
			end
			
			
			
			
			if((State == state12 ))
			begin
				if(FIFO_Empty == 1'b0)
				begin
					State <= state9;
				end
				
				else
				begin
					State <= state13;
				end
			end
				
			if(State == state13 )
			begin
				State <= state14;
			end
			
			if((State == state14 ))
			begin
				if(Start_Interpolation == 1'b1)
				begin
					State <= state1;
				end
				
				else
				begin
					State <= state14;
				end
			end
			
			if((State == state15))
			begin
				State <= state16;
			end
			
			if((State == state16))
			begin
				State <= state1;
			end
			
		end	
	end

	always @(interpolation_time_counter)
	begin
		if(interpolation_time_counter == 16'h00)
		begin
			Interpol_Finished = 1'b1;
		end
		else
		begin
			Interpol_Finished = 1'b0;
		end
	end

	always @ (State)
	begin
		case(State)
		
			power_up:
			begin
				
				Bus_Req               = 1'b0;      
				Byte_WR               = 1'b0;
				Ten_Bytes_RD          = 1'b0;
				FIFO_WR               = 1'b0;
				FIFO_RD               = 1'b0;
				FIFO_Data_Valid       = 1'b0;
				Segment_Finished      = 1'b1;
				interpolation_Started = 1'b1;    //(active low signal) 
				//FIFO_RD_Address       = 8'h00;
				//FIFO_WR_Address       = 8'h00;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b0;
				
				led1              = 1'b0;
				led2              = 1'b0;
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end
		
			state0:
			begin
				
				Bus_Req               = 1'b1;      
				Byte_WR               = 1'b0;
				Ten_Bytes_RD          = 1'b0;
				FIFO_WR               = 1'b0;
				FIFO_RD               = 1'b0;
				FIFO_Data_Valid       = 1'b0;
				Segment_Finished      = 1'b1;
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b0;
				
				led1              = 1'b0;
				led2              = 1'b0;
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end
			
			state1:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)  
				interpolation_Started = 1'b1;			
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0;
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end
			
			state2:
			begin

				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)   
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b0;
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end
			
			state3:
			begin
				
				Bus_Req              = 1'b0;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)   
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b1;
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end
			
			state4:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b1;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)   
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b1;
				led3              = 1'b1;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
			end

			state5:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)  
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b1; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
				
			end

			state6:
			begin
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)          
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b1;
				Increment_FIFO_Capacity = 1'b0; 
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				 Ready             = 1'b1;
				 
				 led1              = 1'b1;
				 led2              = 1'b1; 
				 led3              = 1'b1;
				 led4              = 1'b1;
				 led5              = 1'b1;
				 led6              = 1'b0;
				 led7              = 1'b0;
				 
				 State_Indicator   = 1'b1;
			end

			state7:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)           
				interpolation_Started = 1'b1;	
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0; 
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b1; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
				                                                                                                                                                                                                                                                                                  
			end

			state8:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b1;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)          
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b1;
				led2              = 1'b1; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
				
				
			end

			state9:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b1;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished      = 1'b1;//(active low signal)  
				interpolation_Started = 1'b0;//(active low signal)
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b1; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
				
			end

			state10:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b1;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished     = 1'b1;//(active low signal)          
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b1;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b1;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				
							
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
			end	
			
			state11:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11A:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b001;
				Jerk_RD = 1'b1;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b1;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11B:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b001;
				Jerk_RD = 1'b0; 
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b1;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;

				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11C:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b010;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b1;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b1;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11D:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b010;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b1;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			
			end
			
			state11E:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b011;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b1;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b1;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			
			end
			
			state11F:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b011;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b1; 
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11G:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b100;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b1;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b1;
				
				Pulse   = 1'b1;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11H:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b100;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b1;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b1;
				Dec_RD  = 1'b0;
		
				Pulse   = 1'b1;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11I:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b110;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b1;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;           //required signals for the state
				Dec_RD  = 1'b0;           //required signals for the state
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			state11J:
			begin
			
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b1;
				Segment_Finished       = 1'b1;//(active low signal)    
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b110;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b1; 
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
					
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b1;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b0;
			end
			
			
			
			state12:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)
				interpolation_Started = 1'b0;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
			end
			
			state13:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished     = 1'b0;//(active low signal)
				interpolation_Started = 1'b1; //(active low signal)
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b1;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
			end
			
			state14:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b0;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b0;//(active low signal)
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b1;
				
				State_Indicator   = 1'b1;
			end
			
			state15:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b1;
				FIFO_WR              = 1'b1;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)          
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Increment_FIFO_Capacity = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b1;
				led4              = 1'b1;
				led5              = 1'b0;
				led6              = 1'b0;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
				
				
			end
			
			state16:
			begin
				
				Bus_Req              = 1'b1;  //(active low signal) 
				Byte_WR              = 1'b0;
				Ten_Bytes_RD         = 1'b0;
				FIFO_WR              = 1'b1;
				FIFO_RD              = 1'b0;
				FIFO_Data_Valid      = 1'b0;
				Segment_Finished       = 1'b1;//(active low signal)          
				interpolation_Started = 1'b1;
				Increment_Byte_Counter = 1'b0;
				Decrement_FIFO_Capacity = 1'b0;
				Increment_FIFO_Capacity = 1'b1;
				
				Reg_Sel = 3'b000;
				Jerk_RD = 1'b0;
				Jerk_WR = 1'b0;
				Acc_RD  = 1'b0;
				Acc_WR  = 1'b0;
				Vel_RD  = 1'b0;
				Vel_WR  = 1'b0;
				Pos_RD  = 1'b0;
				Pos_WR  = 1'b0;
				Inc_RD  = 1'b0;
				Dec_RD  = 1'b0;
				
				Pulse   = 1'b0;
				
				
				Ready             = 1'b1;
				
				led1              = 1'b0;
				led2              = 1'b0; 
				led3              = 1'b0;
				led4              = 1'b0;
				led5              = 1'b1;
				led6              = 1'b1;
				led7              = 1'b0;
				
				State_Indicator   = 1'b1;
				
				
			end
			
			

		endcase
	end
		
	always@ ( FIFO_Capacity )
	begin
		if(FIFO_Capacity  == FIFO_DEPTH)
		begin
			FIFO_Full= 1'b1;
		end
		else
		begin
			FIFO_Full= 1'b0;
		end
			
		if(FIFO_Capacity  == 8'h00)
		begin
			FIFO_Empty = 1'b1;
		end
		else
		begin
			FIFO_Empty = 1'b0;
		end
	end
	
	always@ ( posedge FIFO_RD)
	begin
		if(FIFO_RD_Address == FIFO_DEPTH )
		begin
			FIFO_RD_Address = 8'h00;
		end
		else
		begin
			FIFO_RD_Address      = FIFO_RD_Address + 8'h01;
		end
	
	end
	
	always@ ( posedge FIFO_WR)
	begin
		if(FIFO_WR_Address == FIFO_DEPTH )
		begin
			FIFO_WR_Address = 8'h00;
		end
		else
		begin
			FIFO_WR_Address      = FIFO_WR_Address + 8'h01;
		end
	
	end
	
	always@(posedge Increment_Byte_Counter)
	begin
		if(Byte_Counter < 10)
		begin
			Byte_Counter = Byte_Counter + 4'h01;
		end
		else
		begin
			Byte_Counter    = 4'h01;
		end
	end
	
	//always@( posedge Increment_FIFO_Capacity or posedge Decrement_FIFO_Capacity )
	always@(State)
	begin
		if( Increment_FIFO_Capacity == 1'b1)
		begin
			FIFO_Capacity     =  FIFO_Capacity + 8'h01;
		end
		
		else if( Decrement_FIFO_Capacity == 1'b1)
		begin
			FIFO_Capacity     =  FIFO_Capacity - 8'h01;
		end
	
	end
			
	endmodule