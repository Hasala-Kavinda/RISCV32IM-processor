module RegisterFile(
    input wire  clk,
    input wire [4:0] rs1,
    input wire [4:0] rs2,
    input wire [4:0] rd,
    input wire reg_write,
    input wire [31:0] alu_result,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

reg [31:0] registers [0:31]; // 32 bit registers from 0 to 31

//asynchronous (combinational) reads
assign read_data1 = (rs1 == 5'd0) ? 32'd0 : registers[rs1]; // if rs1 is x0 then read data is always 0
assign read_data2 = (rs2 == 5'd0) ? 32'd0 : registers[rs2];

always @(posedge clk ) begin // synchronous write on positive clock egde
    if (reg_write && (rd != 5'd0))// ignore writes to x0
        registers[rd] <= alu_result;// non blocking assignment (simultaneously swap lines, not line after line)
end

endmodule

//read_data is asynchronous because it enables to access data mid clock cycle for single cycle implementation
//alu_result is synchronous because it only writes back (WB stage - the final stage of the pipeline) at the start of the next clock cycle