module imem (
    input logic clk, en,
    input logic [31:0] addr,
    output logic [31:0] instr
);

    logic [31:0] mem [0:1023];

    initial $readmemh("programs/test.hex", mem);

    always_ff @(posedge clk) begin
        if (en) instr <= mem[addr[11:2]];
    end

endmodule