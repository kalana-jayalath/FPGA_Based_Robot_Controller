module Adder_64bit(A_IN,B_IN, SUM_OUT, CARRY_OUT);

		

	input [63:0]A_IN ;
	input [63:0]B_IN ;     // add SW[0] and SW[1] are inputs 
	output[63:0]SUM_OUT;             // LED's are outputs
	output CARRY_OUT; 

	
	wire cout1;
	wire cout2;
	wire cout3;
	wire cout4;
	assign CARRY_OUT = cout4;	
	
	Adder_16bit bit_16_adder_1(.A_In(A_IN[15:0])  , .B_In(B_IN[15:0]) ,.C_In(0)      ,.Sum_Out(SUM_OUT[15:0]), .Carry_Out(cout1));
	Adder_16bit bit_16_adder_2(.A_In(A_IN[31:16]) , .B_In(B_IN[31:16]),.C_In(cout1),.Sum_Out(SUM_OUT[31:16]) ,.Carry_Out(cout2));
	Adder_16bit bit_16_adder_3(.A_In(A_IN[47:32]) , .B_In(B_IN[47:32]),.C_In(cout2),.Sum_Out(SUM_OUT[47:32]) ,.Carry_Out(cout3));
	Adder_16bit bit_16_adder_4(.A_In(A_IN[63:48]) , .B_In(B_IN[63:48]),.C_In(cout3),.Sum_Out(SUM_OUT[63:48]) ,.Carry_Out(cout4));

	
	

	

endmodule