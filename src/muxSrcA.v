//agora tem que ter um negócio pra analisar de onde deve vir a parte do
//primeiro registrador da ALU.
//como o professor não tinah dito que iria querer todas as
//instruções, não sabia que teria que fazer auipc e lui

module mux3SrcA (
    //entradas:
    input wire [31:0] registrador, //rs1
    input wire [31:0] pc,           //aqui ele vai receber de pc
    input wire [1:0]  srcA,        //vem direto da unidade de controle.
    
    //saídas:
    output reg [31:0] saida        //e apenas combinacional.
);

always @(*) begin
    case (srcA)
        2'b00:   saida = registrador;
        2'b01:   saida = pc;
        2'b10:   saida = 32'd0;
        default: saida = 32'd0;
    endcase
end

endmodule
