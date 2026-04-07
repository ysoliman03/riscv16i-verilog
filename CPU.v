module CPU (
    input clk,
    input reset
);

    wire [15:0] instruction;
    wire [2:0] rA, rB, rC;
    wire [9:0] imm;
    wire reg_write, mem_read, beq, jalr;
    wire mem_write;
    wire [2:0] ALUControl;
    wire [15:0] read_data1, read_data2, ALUResult, mem_data, pc, next_pc;

    wire [15:0] sign_extended_imm;
    assign sign_extended_imm = {{6{imm[9]}}, imm};

    wire [15:0] mem_addr;
    assign mem_addr = (instruction[15:13] == 3'b111) ? (read_data2 + sign_extended_imm) :  // LW
                      (instruction[15:13] == 3'b110) ? (read_data1 + sign_extended_imm) :  // SW
                      16'b0;

    wire [15:0] jalr_target;
    assign jalr_target = read_data2 + sign_extended_imm;

    wire [15:0] pc_plus_one;
    assign pc_plus_one = pc + 16'd1;

    ProgramCounter pc_inst (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    ROM instr_mem (
        .clk(clk),
        .pc(pc),
        .instruction(instruction)
    );

    CU cu_inst (
        .instruction(instruction),
        .rA(rA),
        .rB(rB),
        .rC(rC),
        .imm(imm),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .ALUControl(ALUControl),
        .beq(beq),
        .jalr(jalr)
    );

    RegisterFile regfile_inst (
        .clk(clk),
        .read_reg1(rC),
        .read_reg2(rB),
        .write_reg(rA),
        .write_data(jalr ? pc_plus_one :
                    (instruction[15:13] == 3'b111) ? mem_data : ALUResult),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    ALU alu_inst (
        .A((instruction[15:13] == 3'b001 || instruction[15:13] == 3'b010) ? read_data2 : read_data1),
        .B((instruction[15:13] == 3'b001 || instruction[15:13] == 3'b010) ? (imm) :
           (instruction[15:13] == 3'b101 || instruction[15:13] == 3'b010) ? sign_extended_imm :
           (instruction[15:13] == 3'b101 || instruction[15:13] == 3'b110) ? sign_extended_imm :
           read_data2),
        .ALUControl(ALUControl),
        .ALUResult(ALUResult)
    );

    DataMemory data_mem_inst (
        .clk(clk),
        .addr(mem_addr),
        .write_data(read_data1),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .read_data(mem_data)
    );

    // Modified next_pc logic to include JALR
    assign next_pc = jalr ? jalr_target :
                     (beq & (read_data1 == read_data2)) ? (pc + sign_extended_imm) :
                     pc_plus_one;

endmodule
