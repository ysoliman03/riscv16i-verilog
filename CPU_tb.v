`include "proc.v"

module CPU_tb;
    reg clk;
    reg reset;

    // Instantiate the CPU
    CPU uut (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu_test.vcd");
        $dumpvars(0, CPU_tb);

        clk = 0;
        reset = 1;

        // Initialize registers to 0
        uut.regfile_inst.regfile[0] = 0;
        uut.regfile_inst.regfile[1] = 0;
        uut.regfile_inst.regfile[2] = 0;
        uut.regfile_inst.regfile[3] = 0;
        uut.regfile_inst.regfile[4] = 0;
        uut.regfile_inst.regfile[5] = 0;
        uut.regfile_inst.regfile[6] = 0;
        uut.regfile_inst.regfile[7] = 0;

        #10 reset = 0;
        #200;
        $finish;
    end

    // Display detailed information each clock cycle
    always @(posedge clk) begin
        $display("At time %0t:", $time);
        $display("PC: %0d", uut.pc_inst.pc);
        $display("Instruction: %h", uut.instr_mem.instruction);
        $display("rA: %0d, rB: %0d, rC: %0d, imm: %0d", uut.cu_inst.rA, uut.cu_inst.rB, uut.cu_inst.rC, uut.cu_inst.imm);
        $display("ALUControl: %b", uut.cu_inst.ALUControl);
        $display("read_data1: %0d", uut.read_data1);
        $display("read_data2: %0d", uut.read_data2);
        $display("sign_extended_imm: %0d", uut.sign_extended_imm);
        $display("mem_addr: %0d", uut.mem_addr);
        $display("mem_write: %0b", uut.mem_write);
        $display("mem_read: %0b", uut.mem_read);
        $display("Register 2: %0d", uut.regfile_inst.regfile[2]);
        $display("Register 3: %0d", uut.regfile_inst.regfile[3]);
        $display("Register 4: %0d", uut.regfile_inst.regfile[4]);
        $display("Register 5: %0d", uut.regfile_inst.regfile[5]);
        $display("ALU Result: %0d", uut.alu_inst.ALUResult);
        $display("Memory[0]: %0d", uut.data_mem_inst.memory[0]);
        $display("Memory[1]: %0d", uut.data_mem_inst.memory[1]);
        $display("Memory[2]: %0d", uut.data_mem_inst.memory[2]);
        $display("Memory[3]: %0d", uut.data_mem_inst.memory[3]);
        $display("Memory[4]: %0d", uut.data_mem_inst.memory[4]);
        $display("Memory[5]: %0d", uut.data_mem_inst.memory[5]);
        $display("Memory[6]: %0d", uut.data_mem_inst.memory[6]);
        $display("-------------------------------");
    end
endmodule
