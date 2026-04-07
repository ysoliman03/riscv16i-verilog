module ROM (
    input clk,
    input [15:0] pc,
    output reg [15:0] instruction
);

    reg [15:0] instruction_memory [0:31];

    initial begin
        $readmemh("ins.hex", instruction_memory);
    end

    always @(posedge clk) begin
        instruction <= instruction_memory[pc[4:0]];
    end
endmodule
