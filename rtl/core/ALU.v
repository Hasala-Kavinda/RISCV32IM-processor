/*
    ALU module for the processor.
    Performs arithmetic and logical operations based on the alu_select signal.
*/
module ALU (
    input wire alu_select,
    input wire [31:0] read_data1,
    input wire [31:0] read_data2,
    output reg [31:0] alu_result
);
   always @(*) begin
    alu_result = 32'b0; // default value

        case(alu_select)
            1'b1: begin
                alu_result = read_data1 + read_data2;
            end
            default: begin
                alu_result = 32'b0; // default value
            end
        endcase
        
    end

endmodule