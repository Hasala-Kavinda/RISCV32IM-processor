module InstructionMemory #(
    parameter MEM_FILE = "tests/hex/add_test.hex" // keep the program in a separate file so we can easily change it without recompiling the RTL
) (
    input  wire [31:0] pc, // program counter 
    output wire [31:0] instruction // 32 bit instruction at pc
);
    reg [31:0] memory [0:255]; // create 256 words of 32 bit instructions (1KB)
    reg [8*128:0] prog_file; // string to hold the program file name 
    integer i;  // loop variable

    /*
    preload memory with NOPs and then load the program from MEM_FILE
    only run once at the start of simulation
    */
    
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h0000_0013; // NOP (addi x0, x0, 0)


    if ($value$plusargs("PROG=%s", prog_file)) // if the user has specified a program file using the +PROG= argument, use that file instead of the default MEM_FILE
            $readmemh(prog_file, memory);
        else
            $readmemh(MEM_FILE, memory);    // else use the default MEM_FILE
    end
    assign instruction = memory[pc >> 2]; // drop the 2 LSBs since instructions are word

endmodule