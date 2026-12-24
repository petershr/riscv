module dmem (
    input logic clk, we,
    input logic [3:0] be,
    input logic [31:0] addr, wd,
    output logic [31:0] rd
);

    logic [3:0][7:0] mem [0:1023];

    always_ff @(posedge clk) begin
    
        if (we) begin
            if (be[0]) mem[addr[11:2]][0] <= wd[7:0];
            if (be[1]) mem[addr[11:2]][1] <= wd[15:8];
            if (be[2]) mem[addr[11:2]][2] <= wd[23:16];
            if (be[3]) mem[addr[11:2]][3] <= wd[31:24];
        end
        rd <= mem[addr[11:2]];
    
    end
endmodule