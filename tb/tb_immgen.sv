`timescale 1ns/1ps

module tb_immgen;

    logic [31:0] instr, imm;
    int tests = 0;
    int fails = 0;

    immgen dut (.instr(instr), .imm(imm));

    task automatic check(input logic [31:0] test_instr, input logic [31:0] expected);
        instr = test_instr;
        #1;
        tests++;
        if (imm !== expected) begin
            fails++;
            $display("FAIL: instr %h, imm %h, expected %h", instr, imm, expected);
        end
    endtask

    initial begin
    
        check(32'hFFF00093, 32'hFFFFFFFF);   //addi x1, x0, -1
        check(32'h0020A423, 32'h00000008);  //sw x2, 8(x1)
        check(32'hFE000EE3, 32'hFFFFFFFC);  // beq x0, x0, -4
        check(32'h123452B7, 32'h12345000);  //lui x5, 0x12345
        check(32'h008000EF, 32'h00000008);  //jal x1, 8
        check(32'h00000463, 32'h00000008);  //beq x0, x0, 8
        check(32'hFFDFF06F, 32'hFFFFFFFC);  //jal x0, -4

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d failed out of %0d tests", fails, tests);

        $stop;

    end

endmodule