package alu_pkg;
    typedef enum logic [3:0] {
        ALU_ADD = 4'b0000,
        ALU_SUB = 4'b0001,
        ALU_AND = 4'b0010,
        ALU_OR  = 4'b0011,
        ALU_XOR = 4'b0100,
        ALU_SLT = 4'b0101,
        ALU_SLTU = 4'b0110,
        ALU_SLL = 4'b0111,
        ALU_SRL = 4'b1000,
        ALU_SRA = 4'b1001
    } alu_op_t;
endpackage

module alu
    import alu_pkg::*;
    (
        input logic [31:0] a,
        input logic [31:0] b,
        input alu_op_t op,
        output logic [31:0] y,
        output logic zero
    );

    logic [4:0] shamt;
    assign shamt = b[4:0];

    always_comb begin
        case (op)
            ALU_ADD: y = a + b;
            ALU_SUB: y = a - b;
            ALU_AND: y = a & b;
            ALU_OR : y = a | b;
            ALU_XOR: y = a ^ b;
            ALU_SLT: y = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0;
            ALU_SLTU: y = (a < b) ? 32'b1 : 32'b0;
            ALU_SLL: y = a << shamt;
            ALU_SRL: y = a >> shamt;
            ALU_SRA: y = $signed(a) >>> shamt;
            default: y = 32'b0;
        endcase
    end

    assign zero = (y == 32'b0);

endmodule