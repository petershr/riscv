`timescale 1ns/1ps

module tb_top;

    logic clk = 0, reset = 1;
    logic [31:0] wb_data, pc;

    top dut (.*);

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        reset = 0;
        repeat (100) @(negedge clk);

        if (dut.u_regfile.mem[4] === 32'd55) $display("PASS: x4 = 55");
        else $display("FAIL: x4 = %0d, pc = %h", dut.u_regfile.mem[4], pc);
        $stop;
    end
endmodule