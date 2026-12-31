module InstructionMemory #(
    parameter MEM_FILE = "tests/mem/program.mem" // keep the program in a separate file so we can easily change it without recompiling the RTL
) (
    input  wire [31:0] pc, // program counter 
    output wire [31:0] instruction // 32 bit instruction at pc
);
    reg [31:0] memory [0:255]; // create 256 words of 32 bit instructions (1KB)
    integer i;  // loop variable

    /*
    preload memory with NOPs and then load the program from MEM_FILE
    only run once at the start of simulation
    */
    
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h0000_0013; // NOP (addi x0, x0, 0)
        $readmemb(MEM_FILE, memory);
    end
    assign instruction = memory[pc >> 2]; // drop the 2 LSBs since instructions are word

endmodule