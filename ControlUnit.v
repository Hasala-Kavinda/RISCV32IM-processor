module ControlUnit(
    input wire [6:0] opcode,
    output reg  alu_op, // reg because assigned inside an always block
    output reg  reg_write
);

    always @(*) begin // asterisk is for any change
        alu_op = 1'b0; // safe defaults
        reg_write = 1'b0;
        
        case(opcode)
            7'b0110011: begin
                alu_op = 1'b1;
                reg_write = 1'b1;
            end

            default: begin
                    alu_op = 1'b0; // safe defaults
                    reg_write = 1'b0;
            end
        endcase
    end

endmodule

