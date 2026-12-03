// recebe apenas o op code.
module mainDecoder(
    input wire [6:0] opcode,

    //com a implementação da extensão de multiplicação:
    input wire funct7, //vai ser o que vai ditar se irá sair ou não para a multiplicação ou não.
    
    
    output reg regWrite,
    output reg [2:0] immSrc,    // aqui ele dita como o imediato vai ser extendido. agora são 3 bits pra fazer tudo.
    output reg aluSrc,
    output reg [1:0] srcA,      // nova entrada que deve ter para suportar todas as instruções.
    output reg memWrite,
    output reg [1:0] resultSrc, // ajustado para 2 bits com o livro (para suportar o jal)
    output reg branch,

    output reg [1:0] aluOP,     
    // essa parte daqui será a responsável por fazer a outra parte do decodificador funcionar

    output reg resultadoMux, //aqui será a parte que será responsável por selecionar o resultado do multiplexador.
    //quando for 1 ele vai para a multiplicação.
    
    output reg [1:0] jump //eu ia alterar mais coisas, só que isso daqui já basta.

);

//percebi que meu processador não está realizando funções jalr.
//o opcode dela é : 1100111;

always @(*) begin

    // deixei apenas como padrão para mudar apenas se não for o rd1 usado.
    srcA = 2'b00;

    case(opcode) // aqui ele vai atribuir os valores certos com base no op code.
        // lw,tambem vale para lb, lh, lbu, lhu: o opcode e o mesmo, o tamanho/sinal e escolhido na dmem pelo funct3
        7'b0000011: begin
            regWrite  = 1'b1;
            immSrc    = 3'b000;
            aluSrc    = 1'b1;
            memWrite  = 1'b0;
            resultSrc = 2'b01;
            branch    = 1'b0;
            aluOP     = 2'b00;
            jump      = 2'b00;
            resultadoMux = 1'b0;
        end
        // sw,tambem vale para sb e sh: o opcode e o mesmo, o tamanho e escolhido na dmem pelo funct3
        7'b0100011: begin
            regWrite  = 1'b0;
            immSrc    = 3'b001;
            aluSrc    = 1'b1;
            memWrite  = 1'b1;
            resultSrc = 2'bxx;
            branch    = 1'b0;
            aluOP     = 2'b00;
            jump      = 2'b00;
            resultadoMux = 1'b0;
        end
        // R-type
        //todas as instruçoes do tipo M possuem o mesmo op code.
        7'b0110011: begin
            regWrite  = 1'b1;
            immSrc    = 3'bxxx;
            aluSrc    = 1'b0;
            memWrite  = 1'b0;
            resultSrc = 2'b00;
            branch    = 1'b0;
            aluOP     = 2'b10;
            jump      = 2'b00;
            if( funct7 == 1'b0 )begin
                resultadoMux = 1'b0;
            end else begin
                resultadoMux = 1'b1; //aqui ele seleciona a multiplicação.
            end
        end
        // beq, tambem vale para bne, blt, bge, bltu, bgeu: quem diferencia e a ControlUnit pelo funct3
        7'b1100011: begin
            regWrite  = 1'b0;
            immSrc    = 3'b010;
            aluSrc    = 1'b0;
            memWrite  = 1'b0;
            resultSrc = 2'bxx;
            branch    = 1'b1;
            aluOP     = 2'b01;
            jump      = 2'b00;
            resultadoMux = 1'b0;
        end
        // I-type ALU
        7'b0010011: begin
            regWrite  = 1'b1;
            immSrc    = 3'b000;
            aluSrc    = 1'b1;
            memWrite  = 1'b0;
            resultSrc = 2'b00;
            branch    = 1'b0;
            aluOP     = 2'b10;
            jump      = 2'b00;
            resultadoMux = 1'b0;
        end
        // jal
        7'b1101111: begin
            regWrite  = 1'b1;
            immSrc    = 3'b011;
            aluSrc    = 1'bx;
            memWrite  = 1'b0;
            resultSrc = 2'b10;
            branch    = 1'b0;
            aluOP     = 2'bxx;
            jump      = 2'b01;
            resultadoMux = 1'b0;
        end

        //ainda vou ver o que mais é necessário mudar. 
        //agora está indo o jalr
        // jalr

        7'b1100111: begin
            regWrite     = 1'b1;
            immSrc       = 3'b000;
            aluSrc       = 1'b1;
            memWrite     = 1'b0;
            resultSrc    = 2'b10;
            branch       = 1'b0;
            aluOP        = 2'b00;
            jump         = 2'b10;
            resultadoMux = 1'b0;
        end

        // lui
        //isso daqui deu trabalho, nossa senhora.

        7'b0110111: begin
            regWrite     = 1'b1;
            immSrc       = 3'b100; // imediato tipo U
            aluSrc       = 1'b1;
            srcA         = 2'b10;  // entrada A = 0
            memWrite     = 1'b0;
            resultSrc    = 2'b00;  // resultado vem da ALU
            branch       = 1'b0;
            aluOP        = 2'b00;  // soma
            jump         = 2'b00;
            resultadoMux = 1'b0;
        end

        //auipc
        7'b0010111: begin
            regWrite     = 1'b1;
            immSrc       = 3'b100; // imediato tipo U
            aluSrc       = 1'b1;
            srcA         = 2'b01;  // entrada A = pc
            memWrite     = 1'b0;
            resultSrc    = 2'b00;  // resultado vem da ALU
            branch       = 1'b0;
            aluOP        = 2'b00;  // soma
            jump         = 2'b00;
            resultadoMux = 1'b0;
        end

        // fence (0001111) e ecall/ebreak (1110011):
        //  - fence: num processador de um unico nucleo, em ordem e sem cache, nao ha nada a
        //    ordenar, entao ele pode ser implementado como NOP (é permitido pela especificacao).
        //  - ecall/ebreak: exigem a arquitetura privilegiada (CSRs, tratamento de excecao), que
        //    este processador nao tem. Aqui eles sao NOP de proposito (nao escrevem nada, nao
        //    desviam). As instrucoes de CSR (Zicsr) nao fazem parte do RV32IM.
        
        7'b0001111, 7'b1110011: begin
            regWrite     = 1'b0;
            immSrc       = 3'b000;
            aluSrc       = 1'b0;
            memWrite     = 1'b0;
            resultSrc    = 2'b00;
            branch       = 1'b0;
            aluOP        = 2'b00;
            jump         = 2'b00;
            resultadoMux = 1'b0;
        end

        // Caso padrão só pra segurança do hardware
        //só para caso a instrução que eu passei não exista (não é compatível).
        default: begin
            regWrite  = 1'b0;
            immSrc    = 3'b000;
            aluSrc    = 1'b0;
            memWrite  = 1'b0;
            resultSrc = 2'b00;
            branch    = 1'b0;
            aluOP     = 2'b00;
            jump      = 2'b00;
            resultadoMux = 1'b0;
        end
    endcase
end

endmodule