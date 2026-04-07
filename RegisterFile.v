module RegisterFile (
    input clk,
    input [2:0] read_reg1,
    input [2:0] read_reg2,
    input [2:0] write_reg,
    input [15:0] write_data,
    input reg_write,
    output [15:0] read_data1,
    output [15:0] read_data2
);

    reg signed [15:0] regfile [0:7];

    assign read_data1 = regfile[read_reg1];
    assign read_data2 = regfile[read_reg2];

    always @(posedge clk) begin
        if (reg_write)
            regfile[write_reg] <= write_data;
    end
endmodule
