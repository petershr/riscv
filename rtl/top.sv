module top (
    input logic clk, en, we,
    input logic [3:0] be,
    input logic [31:0] iaddr, daddr, wd,
    output logic [31:0] instr, rd
);
    imem u_imem(.clk(clk), .en(en), .addr(iaddr), .instr(instr));
    dmem u_dmem(.clk(clk), .we(we), .be(be), .addr(daddr), .wd(wd), .rd(rd));
    
endmodule