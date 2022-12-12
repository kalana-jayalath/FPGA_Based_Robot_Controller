module Clock_Gen_FIFO
    (
			Reset,
			Clock_50MHz_In,
			Clk_Out
    );
    

    input       	Reset;
    input       	Clock_50MHz_In;
    
	 output reg  	Clk_Out;
    reg [35:0] 		counter;

    parameter   _High_Clk 	= 50_000_000;
	 parameter   _Clk 		= 4_000_000;      
    localparam  _Divisor 	= (_High_Clk/(2*_Clk))-1;


	initial begin
		counter 	= 32'd0;
		Clk_Out 	= 0;
	end


	always @(posedge Clock_50MHz_In ) begin
	
			if(counter == _Divisor) begin
				 counter <= 32'd0;
				 Clk_Out <= ~Clk_Out;
			end
			else begin
				 counter <= counter + 32'd1;
			end
		//end//end not Reset
	end//end always

endmodule