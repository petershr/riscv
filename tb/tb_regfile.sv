`timescale 1ns/1ps

module tb_regfile;

    logic clk = 0;
    logic we;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] wd, rd1, rd2;

    int tests = 0;
    int fails = 0;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd), .wd(wd), .rd1(rd1), .rd2(rd2));

    always #5 clk = ~clk;

    task automatic write_reg(input logic [4:0] addr, input logic [31:0] data, input logic en); 
        @(negedge clk); 
        we = en;
        rd = addr;
        wd = data; 
        @(negedge clk);
        we = 0;
    endtask

    task automatic check(input logic [4:0] a1, input logic [4:0] a2, input logic [31:0] exp1, input logic [31:0] exp2);
        rs1 = a1;
        rs2 = a2;
        #1; 
        tests++;
        if (rd1 !== exp1 || rd2 !== exp2) begin
            fails++;
            $display("FAIL rs1=%0d rs2=%0d: rd1=%h rd2=%h, expected %h %h", a1, a2, rd1, rd2, exp1, exp2);
        end
    endtask

    initial begin
    
        we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;

        //write, then read both ports
        write_reg(5'd5, 32'h12345678, 1);
        check(5'd5, 5'd5, 32'h12345678, 32'h12345678);

        //x0 stays zero
        write_reg(5'd0, 32'hBEEE4321, 1);
        check(5'd0, 5'd0, 32'd0, 32'd0);

        //we = 0 changes nothing
        write_reg(5'd5, 32'hFFFFFFFF, 0);
        check(5'd5, 5'd5, 32'h12345678, 32'h12345678);

        //two different registers 
        write_reg(5'd31, 32'h4321F00D, 1);
        check(5'd5, 5'd31, 32'h12345678, 32'h4321F00D);
        check(5'd31, 5'd0, 32'h4321F00D, 32'd0);

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d of %0d tests failed", fails, tests);
        
        $stop;

    end

endmodule