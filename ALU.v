module ALU (
    input wire alu_select,
    input wire [31:0] read_data1,
    input wire [31:0] read_data2,
    output reg [31:0] alu_result
);
    always @(*) begin

        case(alu_select)
            1'b1: begin
                alu_result = read_data1 + read_data2;
            end
        endcase
        
    end

endmodule