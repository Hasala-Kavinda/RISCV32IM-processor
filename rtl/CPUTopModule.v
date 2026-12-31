/*
    Top-level module for the processor.
    Instantiates the Program Counter, Instruction Memory, Control Unit, Register File, ALU Controller, and ALU.
*/
module CPUTopModule (
    input wire clk,
    input wire reset
);
    wire [31:0] pc;
    wire [31:0] pc_plus4; // pc + 4 for the next instruction address
    wire [31:0] next_pc; // next pc value to be loaded into the program counter
    wire [31:0] instruction;

    // Instruction fields for the add instruction format
    wire [6:0] opcode = instruction[6:0];
    wire [2:0] funct3 = instruction[14:12];
    wire [6:0] funct7 = instruction[31:25];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];
    wire [4:0] rd     = instruction[11:7];

    // Control signals
    wire reg_write;
    wire alu_op;
    wire alu_select;

    // Data wires
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] alu_result;

    assign pc_plus4 = pc + 32'd4;
    assign next_pc  = pc_plus4;

    ProgramCounter programCounter (
        .clk     (clk),
        .reset   (reset),
        .next_pc (next_pc),
        .pc      (pc)
    );

    InstructionMemory instructionMemory (
        .pc          (pc),
        .instruction (instruction)
    );

    ControlUnit controlUnit (
        .opcode    (opcode),
        .alu_op    (alu_op),
        .reg_write (reg_write)
    );

    RegisterFile registerFile (
        .clk        (clk),
        .reset      (reset),
        .rs1        (rs1),
        .rs2        (rs2),
        .rd         (rd),
        .reg_write  (reg_write),
        .write_data (alu_result),
        .read_data1 (read_data1),
        .read_data2 (read_data2)
    );

    ALUController aluController (
        .alu_op     (alu_op),
        .funct3     (funct3),
        .funct7     (funct7),
        .alu_select (alu_select)
    );

    ALU alu (
        .alu_select (alu_select),
        .read_data1 (read_data1),
        .read_data2 (read_data2),
        .alu_result (alu_result)
    );
endmodule