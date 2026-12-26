module top 
    import alu_pkg::*;
    import ctrl_pkg::*;
(
    input logic clk, reset,
    output logic [31:0] pc, wb_data
);
    logic [31:0] pc_next, instr, imm, rs1_data, rs2_data;
    logic [31:0] alu_a, alu_b, alu_y, mem_rd;
    logic reg_write, mem_write, branch, jal, jalr, zero, taken;
    a_sel_t a_sel;
    b_sel_t b_sel;
    wb_sel_t wb_sel;
    alu_op_t alu_op;

    always_ff @(posedge clk) pc <= pc_next;

    imem u_imem(.clk(clk), .en(1'b1), .addr(pc_next), .instr(instr));
    control u_control(.*);
    immgen u_immgen(.*);
    alu u_alu(.a(alu_a), .b(alu_b), .op(alu_op), .y(alu_y), .zero(zero));
    regfile u_regfile   (.clk(clk), .we(reg_write & ~reset), .rs1(instr[19:15]), .rs2(instr[24:20]), 
                        .rd(instr[11:7]), .wd(wb_data), .rd1(rs1_data), .rd2(rs2_data));
    dmem u_dmem(.clk(~clk), .we(mem_write & ~reset), .be(4'b1111), .addr(alu_y), .wd(rs2_data), .rd(mem_rd));

    assign alu_a = (a_sel == A_PC) ? pc : (a_sel == A_ZERO ? 32'b0 : rs1_data);
    assign alu_b = (b_sel == B_IMM) ? imm : rs2_data;
    assign wb_data = (wb_sel == WB_ALU) ? alu_y : (wb_sel == WB_MEM ? mem_rd : pc + 32'd4);

    always_comb begin
        case (instr[14:12])
            3'b000, 3'b101, 3'b111:     taken = zero; //beq, bge, bgeu
            3'b001, 3'b100, 3'b110:     taken = ~zero; //bne, blt, bltu
            default:                    taken = 1'b0;
        endcase

        if (reset)                          pc_next = 0;
        else if (jalr)                      pc_next = {alu_y[31:1], 1'b0};
        else if (jal || (branch && taken))  pc_next = pc + imm;
        else                                pc_next = pc + 4;
    end

endmodule