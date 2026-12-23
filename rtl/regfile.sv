module regfile (
    input logic clk, we,
    input logic [4:0] rs1, rs2, rd,
    input logic [31:0] wd,
    output logic [31:0] rd1, rd2
);

    logic [31:0] mem [31:0];
    always_ff @(posedge clk) begin
        if (we) begin
            mem[rd] <= wd;
        end
    end

    assign rd1 = rs1 ? mem[rs1] : 32'h00000000;
    assign rd2 = rs2 ? mem[rs2] : 32'h00000000;

endmodule