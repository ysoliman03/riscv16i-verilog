module DataMemory (
    input clk,
    input [15:0] addr,
    input [15:0] write_data,
    input mem_write,
    input mem_read,
    output reg [15:0] read_data
);

    reg [15:0] memory [0:255];

    always @(posedge clk) begin
        if (mem_write)
            memory[addr[7:0]] <= write_data;
    end

    always @(*) begin
        if (mem_read)
            read_data = memory[addr[7:0]];
        else
            read_data = 16'b0;
    end
endmodule
