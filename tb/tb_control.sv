`timescale 1ns/1ps

module tb_control;

    import alu_pkg::*;
    import ctrl_pkg::*;

    logic [31:0] instr;
    logic reg_write, mem_write, branch, jal, jalr;
    a_sel_t a_sel;
    b_sel_t b_sel;
    wb_sel_t wb_sel;
    alu_op_t alu_op;
    
    int tests = 0;
    int fails = 0;

    control dut (.*);

    //flags => {reg_write, mem_write, branch, jal, jalr}
    task automatic check(input logic [31:0] i, input logic [4:0] flags, input a_sel_t a, input b_sel_t b, input wb_sel_t wb, input alu_op_t op);
        instr = i;
        #1; 
        tests++;
        if ({reg_write, mem_write, branch, jal, jalr} !== flags || a_sel !== a || b_sel !== b || wb_sel !== wb || alu_op !== op) begin
            fails++;
            $display("FAIL %h: flags = %b a=%s b=%s wb=%s op=%s", instr, {reg_write, mem_write, branch, jal, jalr}, a_sel.name(), b_sel.name(), wb_sel.name(), alu_op.name());
        end 
    endtask

    initial begin
        check(32'h002081B3, 5'b10000, A_RS1, B_RS2, WB_ALU, ALU_ADD); //add
        check(32'h402081B3, 5'b10000, A_RS1, B_RS2, WB_ALU, ALU_SUB); //sub
        check(32'hFFF00093, 5'b10000, A_RS1, B_IMM, WB_ALU, ALU_ADD); //addi
        check(32'h40415093, 5'b10000, A_RS1, B_IMM, WB_ALU, ALU_SRA); //shift right arithmetic i 
        check(32'h0080A283, 5'b10000, A_RS1, B_IMM, WB_MEM, ALU_ADD); //Load
        check(32'h0020A423, 5'b01000, A_RS1, B_IMM, WB_ALU, ALU_ADD); //Store
        check(32'hFE000EE3, 5'b00100, A_RS1, B_RS2, WB_ALU, ALU_SUB); //beq Branch with sub
        check(32'h0020E463, 5'b00100, A_RS1, B_RS2, WB_ALU, ALU_SLTU); //bltu Branch with sltu
        check(32'h008000EF, 5'b10010, A_RS1, B_RS2, WB_PC4, ALU_ADD); //jal - link write
        check(32'h00008067, 5'b10001, A_RS1, B_IMM, WB_PC4, ALU_ADD); //jalr - link write and immediate
        check(32'h123452B7, 5'b10000, A_ZERO, B_IMM, WB_ALU, ALU_ADD); //lui - A is zero
        check(32'h12345297, 5'b10000, A_PC, B_IMM, WB_ALU, ALU_ADD); //auipc - A is PC

        if (fails == 0) $display("PASS: all %0d tests", tests);
        else            $display("%0d failed out of %0d tests", fails, tests);
        $stop;
    end

endmodule