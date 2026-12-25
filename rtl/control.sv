package ctrl_pkg;
    typedef enum logic [1:0] {A_RS1, A_PC, A_ZERO} a_sel_t;
    typedef enum logic {B_RS2, B_IMM} b_sel_t;
    typedef enum logic [1:0] {WB_ALU, WB_MEM, WB_PC4} wb_sel_t;
endpackage

module control 
    import alu_pkg::*;
    import ctrl_pkg::*;
(
    input logic [31:0] instr,
    output logic reg_write, mem_write, branch, jal, jalr,
    output a_sel_t a_sel,
    output b_sel_t b_sel,
    output wb_sel_t wb_sel,
    output alu_op_t alu_op
);

    logic [6:0] opcode;
    logic [2:0] func3;

    assign opcode = instr[6:0];
    assign func3 = instr[14:12];

    always_comb begin
        reg_write = 0;
        mem_write = 0;
        branch = 0;
        jal = 0;
        jalr = 0;
        a_sel = A_RS1;
        b_sel = B_RS2;
        wb_sel = WB_ALU;
        alu_op = ALU_ADD;

        case (opcode)
            7'b0110011: begin       //R-type
                reg_write = 1;
                case (func3)
                    3'b000: alu_op = instr[30] ? ALU_SUB: ALU_ADD;
                    3'b001: alu_op = ALU_SLL;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b101: alu_op = instr[30] ? ALU_SRA : ALU_SRL;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                endcase
            end
            7'b0010011: begin       //I-type
                reg_write = 1;
                b_sel = B_IMM;
                case (func3)
                    3'b000: alu_op = ALU_ADD;
                    3'b001: alu_op = ALU_SLL;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b101: alu_op = instr[30] ? ALU_SRA : ALU_SRL;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;    
                endcase
            end
            7'b0000011: begin       //Load
                reg_write = 1;
                b_sel = B_IMM;
                wb_sel = WB_MEM;
            end
            7'b0100011: begin       //Store
                b_sel = B_IMM;
                mem_write = 1;
            end
            7'b1100011: begin       //branch
                branch = 1;
                case (func3) 
                    3'b000, 3'b001: alu_op = ALU_SUB;
                    3'b100, 3'b101: alu_op = ALU_SLT;
                    3'b110, 3'b111: alu_op = ALU_SLTU;
                endcase
            end
            7'b1101111: begin       //jal
                reg_write = 1;
                wb_sel = WB_PC4;
                jal = 1;
            end
            7'b1100111: begin       //jalr
                reg_write = 1;
                b_sel = B_IMM;
                wb_sel = WB_PC4;
                jalr = 1;
            end
            7'b0110111: begin       //lui
                reg_write = 1;
                a_sel = A_ZERO;
                b_sel = B_IMM;
            end
            7'b0010111: begin       //auipc
                reg_write = 1;
                a_sel = A_PC;
                b_sel = B_IMM;
            end
            default: ;

        endcase
    end
endmodule