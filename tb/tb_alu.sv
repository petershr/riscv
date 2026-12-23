`timescale 1ns/1ps

module tb_alu;
    import alu_pkg::*;
    
    logic [31:0] a, b, y;
    logic zero;
    alu_op_t op;

    int tests = 0;
    int fails = 0;

    alu dut (.a(a), .b(b), .op(op), .y(y), .zero(zero));

    task automatic check(input logic [31:0] ta, input logic [31:0] tb, input alu_op_t top_op, input logic [31:0] expected);
        a = ta; 
        b = tb;
        op = top_op;
        #1;
        tests++;
        if (y !== expected || zero !== (expected == 32'b0)) begin
            fails++;
            $display("FAIL %s a=%h b=%h: y=%h zero=%b, expected y=%h", op.name(), a, b, y, zero, expected);
        end 
    endtask

    initial begin
        check(32'd5,            32'd7,          ALU_ADD,    32'd12);
        check(32'hFFFFFFFF,     32'd1,          ALU_ADD,    32'd0);         //wraparound
        check(32'd5,            32'd7,          ALU_SUB,    32'hFFFFFFFE);
        check(32'd9,            32'd9,          ALU_SUB,    32'd0);         //zero flag

        check(32'd1,            32'd31,         ALU_SLL,    32'h80000000);
        check(32'd1,            32'd33,         ALU_SLL,    32'd2);         //shamt = 1
        check(32'h80000000,     32'd4,          ALU_SRL,    32'h08000000);
        check(32'h80000000,     32'd4,          ALU_SRA,    32'hF8000000);  //sign fill
        check(32'h40000000,     32'd4,          ALU_SRA,    32'h04000000);

        check(32'hFFFFFFFF,     32'd1,          ALU_SLT,    32'd1);         //-1 < 1
        check(32'hFFFFFFFF,     32'd1,          ALU_SLTU,   32'd0);         //max > 1
        check(32'd1,            32'hFFFFFFFF,   ALU_SLT,    32'd0); 
        check(32'd1,            32'hFFFFFFFF,   ALU_SLTU,   32'd1);
        check(32'h80000000,     32'h7FFFFFFF,   ALU_SLT,    32'd1);         //signed extremes

        check(32'hF0F0F0F0,     32'h0FF00FF0,   ALU_XOR,    32'hFF00FF00);
        check(32'hF0F0F0F0,     32'h0FF00FF0,   ALU_OR,     32'hFFF0FFF0);
        check(32'hF0F0F0F0,     32'h0FF00FF0,   ALU_AND,    32'h00F000F0);

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d of %0d tests failed", fails, tests);
        $stop;

    end
endmodule