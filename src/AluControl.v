module aluControl(
    input wire [1:0] aluop,      // vem do mainDecoder
    input wire op,               // bit 5 do opcode (instr[5])
    input wire [2:0] funct3,     // instr[14:12]
    input wire funct7b,          // bit 5 do funct7 (instr[30])

    //essa saída deverá ser alterada para conseguir suportar multiplicações e divisões.
    //terá que ter mais bits.
    output reg [3:0] aluControl  
    // agora 4 bits. como eu preciso atender todas as instruções, eu preciso de um bit a mais para suportar mai sinstruções


);

    wire [1:0] licacao = {op, funct7b}; // ponto e vírgula adicionado

    // a tabela abaixo foi reescrita para cobrir todas as operacoes do RV32I.
    // os codigos de 4 bits precisam bater com o que eu escolhi da ALU (ALU.v):
    // 0000 add | 0001 sub | 0010 and | 0011 or | 0100 xor | 0101 slt
    // 0110 sltu | 0111 sll | 1000 srl | 1001 sra
    
    always @(*) begin
        case (aluop)
            2'b00: begin
                aluControl = 4'b0000; // add (lw, sw)
                                      // [NOVO] tambem usado por jalr, lui e auipc
            end
            2'b01: begin
                aluControl = 4'b0001; // sub (beq)
                                      // [NOVO] tambem usado por bne, blt, bge, bltu, bgeu
                                      // [NOVO] (quem decide o desvio e a ControlUnit, pelo funct3)
            end
            2'b10: begin
                case (funct3)
                    3'b000: begin
                        case (licacao)
                            2'b11:   aluControl = 4'b0001; // sub
                            default: aluControl = 4'b0000; // add, addi
                        endcase
                    end
                    3'b001:  aluControl = 4'b0111; // sll, slli
                    3'b010:  aluControl = 4'b0101; // slt, slti
                    3'b011:  aluControl = 4'b0110; // sltu, sltiu
                    3'b100:  aluControl = 4'b0100; // xor, xori
                    3'b101: begin                  // srl/srli ou sra/srai
                        // o bit 30 da instrucao (funct7b) diferencia as coisas.
                        // aqui nao precisa olhar o "op": no srli/srai o bit 30 faz parte do imm[11:5].
                        if (funct7b) aluControl = 4'b1001; // sra, srai
                        else         aluControl = 4'b1000; // srl, srli
                    end
                    3'b110:  aluControl = 4'b0011; // or, ori
                    3'b111:  aluControl = 4'b0010; // and, andi
                    default: aluControl = 4'b0000;
                endcase
            end
            default: aluControl = 4'b0000;
        endcase
    end

endmodule