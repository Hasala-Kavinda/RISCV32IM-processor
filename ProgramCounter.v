module ProgramCounter (
    input wire  clk,
    input wire reset,
    input wire [31:0] next_pc, // next_pc is a wire
    output reg [31:0] pc // instruction address
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc <= 32'd0;
        else 
            pc <= next_pc;
        
    end
endmodule