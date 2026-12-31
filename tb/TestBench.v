/*
    Testbench for the processor
    This testbench initializes the CPU, load registers, and runs a simulation
*/

`timescale 1ns/1ps // #1 means 1 ns and 1 ps is the precision

module TestBench; // no inputs ; no outputs

    reg clk;
    reg reset;
    
    integer i;

    CPUTopModule cpuTopModule (
        .clk (clk),
        .reset (reset)
    );

    initial begin //  run only one time
        clk = 1'b0;
        forever #5 clk = ~clk; // forever ends at $finish line
        //holds clk at 1 for 5 ns then flips to 0 
    end

    initial begin

        $dumpfile("sim/waves/cpu.vcd");
        $dumpvars(0, TestBench); // record all signals   

        for (i = 0; i < 32; i = i + 1) begin
            $dumpvars(0, cpuTopModule.registerFile.registers[i]);
        end

        // hold reset for 1 clock cycle so pc starts from 0
        reset = 1'b1;
        #10; //delay
        reset = 1'b0;

        //preload registers (only inside intial or always blocks)
        cpuTopModule.registerFile.registers[1] = 32'd10;
        cpuTopModule.registerFile.registers[2] = 32'd15; 

        #100; // let the cpu execute for 10 clock cycles

        $display("Simulation Finished!");
        $display("\n--- Register Dump ---");
        for (i = 0; i < 32; i = i + 1) 
        begin
            $display("x%02d = %0d (0x%08h)",
             i,
             $signed(cpuTopModule.registerFile.registers[i]),
             cpuTopModule.registerFile.registers[i]);
        end
        $finish;

    end

    always @(posedge clk ) begin // print state on every rising egde
        if (!reset) begin
            $display("t=%0t ns| PC=%0d | instruction=%b | rd=x%0d | alu_result=%0d",
            $time, cpuTopModule.pc, cpuTopModule.instruction, cpuTopModule.rd, cpuTopModule.alu_result);
        end
    end

endmodule