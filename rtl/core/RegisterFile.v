/*
    Register File module of the processor.It contains the 32 standard risc v registers. 
*/
module RegisterFile(
    input wire clk,
    input wire reset,
    input wire [4:0] rs1,  // register source 1 address
    input wire [4:0] rs2,  // register source 2 address
    input wire [4:0] rd,   // register destination address
    input wire reg_write,  // register write enable
    input wire [31:0] write_data, // data to be written
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

reg [31:0] registers [0:31]; // 32 bit registers from 0 to 31
integer i;

//asynchronous reads
assign read_data1 = (rs1 == 5'd0) ? 32'd0 : registers[rs1]; // if rs1 is x0 then read data is always 0
assign read_data2 = (rs2 == 5'd0) ? 32'd0 : registers[rs2];

always @(posedge clk ) begin // synchronous write on positive clock egde
    if (reset) begin
        
        for (i = 0; i < 32; i +=1)
            registers[i] <= 32'd0; // reset all registers to 0
    end
    else if (reg_write && (rd != 5'd0)) begin // if the write enable is high and rd is not x0 then write the data to the register
        registers[rd] <= write_data; // write data to the register
    end
end

endmodule