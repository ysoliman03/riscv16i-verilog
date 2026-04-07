module CU (
    input [15:0] instruction,
    output reg [2:0] rA,
    output reg [2:0] rB,
    output reg [2:0] rC,
    output reg signed [9:0] imm,
    output reg reg_write,
    output reg mem_write,
    output reg mem_read,
    output reg beq,
    output reg jalr,
    output reg [2:0] ALUControl
);

    always @(*) begin
        // Default values
        reg_write = 0;
        mem_write = 0;
        mem_read = 0;
        ALUControl = 3'b000;
        jalr = 0;
        beq = 0;
        rC = 0;

        case (instruction[15:13])
            3'b000: // ADD
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                rC = instruction[2:0];
                imm = 0;
                reg_write = 1;
                ALUControl = 3'b000;
            end
            3'b001: // ADDI
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                imm = {{3{instruction[6]}}, instruction[6:0]};
                reg_write = 1;
                ALUControl = 3'b000;
            end
            3'b010: // SUBI
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                imm = {{3{instruction[6]}}, instruction[6:0]};
                reg_write = 1;
                ALUControl = 3'b001;
            end
            3'b011: // BEQ
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                rC = rA;
                imm = {{3{instruction[6]}}, instruction[6:0]};
                beq = 1;
            end
            3'b100: // JALR
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                rC = rA;
                imm = {{3{instruction[6]}}, instruction[6:0]};
                jalr = 1;
                reg_write = 1;
            end
            3'b101: // LUI
            begin
                rA = instruction[12:10];
                rC = rA;
                imm = instruction[9:0];
                reg_write = 1;
                ALUControl = 3'b101;
            end
            3'b110: // SW
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                rC = rA;
                imm = {{3{instruction[6]}}, instruction[6:0]};
                mem_write = 1;
            end
            3'b111: // LW
            begin
                rA = instruction[12:10];
                rB = instruction[9:7];
                rC = rA;
                imm = {{3{instruction[6]}}, instruction[6:0]};
                reg_write = 1;
                mem_read = 1;
            end
        endcase
    end
endmodule
