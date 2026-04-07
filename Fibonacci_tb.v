`include "proc.v"

module Fibonacci_tb;
    reg clk;
    reg reset;
    integer i;

    // Instantiate the CPU
    CPU uut (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("fibonacci.vcd");
        $dumpvars(0, Fibonacci_tb);

        // Initialize signals
        clk = 0;
        reset = 1;

        // Initialize registers
        uut.regfile_inst.regfile[0] = 0;
        uut.regfile_inst.regfile[1] = 0;
        uut.regfile_inst.regfile[2] = 1;
        uut.regfile_inst.regfile[3] = 1;
        uut.regfile_inst.regfile[4] = 100;

        // Display initial instruction memory contents
        $display("Initial Instruction Memory:");
        for (i = 0; i < 13; i = i + 1) begin
            $display("i = %0d", 
            i, " %0h", uut.instr_mem.instruction_memory[i]);
        end
        $display("-------------------------------");

        // Apply reset
        #10 reset = 0;

        // Run for enough cycles to complete the Fibonacci sequence
        #500; // Increased simulation time

        $finish;
    end

    // Display detailed information each clock cycle
    always @(posedge clk) begin
        $display("Time: %0t, PC: %0d", $time, uut.pc_inst.pc);
        $display("Instruction: %0h", uut.instr_mem.instruction);
        $display("R0: %0d, R1: %0d, R2: %0d, R3: %0d, R4: %0d",
            uut.regfile_inst.regfile[0],
            uut.regfile_inst.regfile[1],
            uut.regfile_inst.regfile[2],
            uut.regfile_inst.regfile[3],
            uut.regfile_inst.regfile[4]);
        $display("ALU Result: %0d", uut.alu_inst.ALUResult);
        $display("Memory Write: %0b, Memory Read: %0d", uut.mem_write, uut.mem_read);
        $display("-------------------------------");
    end
endmodule
