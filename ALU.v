module ALU (
    input signed [15:0] A,
    input signed [15:0] B,
    input [2:0] ALUControl,
    output reg signed [15:0] ALUResult
);

    always @(*) begin
        case (ALUControl)
            3'b000: ALUResult = A + B;       // ADD (signed)
            3'b001: ALUResult = A - B;       // SUB (signed)
            3'b101: ALUResult = {B[9:0], 6'b000000}; // LUI
            default: ALUResult = 0;
        endcase
    end
endmodule
