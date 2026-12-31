module ALUController (
    input wire alu_op,
    input wire [2:0] funct3,
    input wire [6:0] funct7,
    output reg alu_select
);
    always @(*) begin
        alu_select = 1'b0;

        case(alu_op)
            1'b1: begin
                case(funct3)
                    3'b000: begin
                        case(funct7)
                            7'b0000000: alu_select = 1'b1; //ADD
                        endcase
                    end
                endcase
            end  
        endcase
        
    end
endmodule