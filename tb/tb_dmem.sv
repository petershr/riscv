`timescale 1ns/1ps

module tb_dmem;

    logic clk = 0;
    logic we = 0;
    logic [3:0] be = 0;
    logic [31:0] addr = 0, wd = 0, rd;

    int tests = 0;
    int fails = 0;

    //dmem dut (.clk(clk), .we(we), .be(be), .addr(addr), .wd(wd), .rd(rd));
    dmem dut(.*);

    always #5 clk = ~clk;

    task automatic write_mem(input logic [31:0] a, d, input logic [3:0] b); 
        @(negedge clk); 
        addr = a;
        wd = d; 
        be = b;
        we = 1;
        @(negedge clk);
        we = 0;
    endtask

    task automatic check(input logic [31:0] a, expected);
        addr = a;
        @(negedge clk); 
        tests++;
        if (rd !== expected) begin 
            fails++;
            $display("FAIL: addr %h, got %h, expected %h", a, rd, expected);
        end
    endtask

    initial begin
    
        write_mem(32'd0, 32'h11223344, 4'b1111);
        check(32'd0, 32'h11223344);

        write_mem(32'd0, 32'h000000AA, 4'b0001);
        check(32'd0, 32'h112233AA);

        write_mem(32'd0, 32'h0000BB00, 4'b0010);
        check(32'd0, 32'h1122BBAA);

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d of %0d tests failed", fails, tests);
        
        $stop;

    end

endmodule