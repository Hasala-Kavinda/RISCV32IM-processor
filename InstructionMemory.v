module InstructionMemory (
    input wire [31:0] pc, // 0,4,8, ...
    output wire [31:0] instruction
);

// 256 words of 32 bit instructions (1KB)
reg [31:0] memory [0:255];

initial begin
        $readmemb("program.mem", memory);
    end

    assign instruction = memory[pc[9:2]]; // Word aligned read: divide PC (Byte-addressed) by 4 and drop [31:10] since its only 256 instructions ([9:2] is 8-bits = 256)


endmodule