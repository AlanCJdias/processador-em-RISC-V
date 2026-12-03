// ALU combinacional (apenas as operacoes usadas neste exemplo: ADD, SUB,
// AND, OR). Selecao feita pelo controle simplificado do testbench.

module alu (
    input wire [31:0] SrcA,
    input wire [31:0] SrcB,

    //aqui deve ser atualizado, como eu vou fazer mais operações de ULA, deverá ser atualizado para mais bits.
    input wire [3:0] ALUControl, // apenas 3 bits para bater com o UnitControl


    output reg [31:0] ALUResult,
    output wire Zero,

    //esses dois sinais são apenas para quando tiver blt/bge (com sinal) e bltu/bgeu (sem sinal).
    output wire Lt,
    output wire Ltu

);

//como eu poss escolher a vontade o formato do alucontrol, vou estolher os valores e depois eu coloco certinho na unidade de controle.

    localparam ALU_ADD = 4'b0000;
    localparam ALU_SUB = 4'b0001;
    localparam ALU_AND = 4'b0010;
    localparam ALU_OR  = 4'b0011;
    localparam ALU_XOR  = 4'b0100; // xor, xori
    localparam ALU_SLT  = 4'b0101; // slt, slti   (comparacao COM sinal)
    localparam ALU_SLTU = 4'b0110; // sltu, sltiu (comparacao SEM sinal)
    localparam ALU_SLL  = 4'b0111; // sll, slli   (shift logico para a esquerda)
    localparam ALU_SRL  = 4'b1000; // srl, srli   (shift logico para a direita)
    localparam ALU_SRA  = 4'b1001; // sra, srai   (shift aritmetico para a direita)


    always @(*) begin
        case (ALUControl)
            ALU_ADD: ALUResult = SrcA + SrcB;
            ALU_SUB: ALUResult = SrcA - SrcB;
            ALU_AND: ALUResult = SrcA & SrcB;
            ALU_OR:  ALUResult = SrcA | SrcB;
            ALU_XOR:  ALUResult = SrcA ^ SrcB;
            ALU_SLT:  ALUResult = {31'd0, ($signed(SrcA) < $signed(SrcB))};
            ALU_SLTU: ALUResult = {31'd0, (SrcA < SrcB)};
            ALU_SLL:  ALUResult = SrcA << SrcB[4:0];
            ALU_SRL:  ALUResult = SrcA >> SrcB[4:0];
            ALU_SRA:  ALUResult = $signed(SrcA) >>> SrcB[4:0];
            default: ALUResult = 32'd0;
        endcase
    end

    assign Zero = (ALUResult == 32'd0);

    assign Lt  = ($signed(SrcA) < $signed(SrcB));
    assign Ltu = (SrcA < SrcB);

endmodule