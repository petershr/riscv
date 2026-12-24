`timescale 1ns/1ps

module tb_imem;

    logic clk = 0;
    logic en = 1;
    logic [31:0] addr = 0, instr;

    int tests = 0;
    int fails = 0;

    imem dut (.*);
    always #5 clk = ~clk;

    task automatic check(input logic [31:0] a, expected);
        addr = a;
        @(negedge clk);
        tests++;
        if (instr !== expected) begin
            fails++;
            $display("FAIL: addr %h, got %h, expected %h", a, instr, expected);
        end
    endtask

    initial begin
        check(32'd0, 32'hFFF00093);
        check(32'd4, 32'h0020A423);
        check(32'd8, 32'h123452B7);
        
        en = 0;
        check(32'd0, 32'h123452B7);

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d failed out of %0d tests", fails, tests);

        $stop;
    end

endmodule