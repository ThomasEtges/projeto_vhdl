UNIVERSIDADE DE SANTA CRUZ DO SUL – UNISC
Projeto de Sistemas Digitais
Trabalho Prático: Calculadora com Memória, Unidade de
Controle e Multiplicador por Somas Sucessivas
Item Informação
Tópico VHDL – descrição, integração e simulação de sistemas digitais.
Equipe Até 4 componentes por grupo.
Valor do Trabalho VHDL 20% da Nota Final.
Códigos-fonte VHDL;
Entregáveis Relatório;
Apresentação para professor e turma.
Data de entrega e apresentação 08 de dezembro de 2026.
1. Objetivos
Este trabalho tem como objetivo exercitar o projeto hierárquico de um sistema digital completo em
VHDL, separando parte operativa e parte de controle, e integrando blocos de naturezas distintas
(memória, registradores, máquina de estados e unidade aritmética). Ao final, o aluno deverá ser
capaz de:
• descrever em VHDL uma memória síncrona (RAM) de 16 posições × 8 bits;
• projetar uma unidade de controle baseada em máquina de estados finitos (FSM) que
sequencie fases de programação e de execução;
• reutilizar e adaptar um multiplicador por somas sucessivas (MSS), descrito em ASM, BO e BC
(Anexo A);
• realizar o handshake entre módulos cujo tempo de operação é variável (data-dependent);
• verificar o sistema por meio de testbench e análise de formas de onda.
2. Descrição Geral
Deverá ser projetada uma Unidade de Cálculo MSS (Multiplicador por Somas Sucessivas) cuja
única operação é a multiplicação entre os dois nibbles (4 bits) que compõem cada byte armazenado
em uma memória. O sistema opera em duas fases:
1. Fase de programação: a memória de 16 posições é preenchida, uma posição por vez, com
bytes fornecidos externamente.
2. Fase de execução (automática): a unidade de controle percorre as 16 posições da memória.
Cada byte lido é carregado em um registrador, desmembrado em dois nibbles, e esses nibbles
são multiplicados pelo MSS. Quando o MSS sinaliza o fim da multiplicação, o resultado é
disponibilizado e o próximo byte é lido da memória.
Como o MSS realiza a multiplicação por somas sucessivas, o número de ciclos de clock gasto em
cada operação varia de acordo com os valores dos nibbles. A unidade de controle deve,
Projeto de Sistemas Digitais – Página 1

portanto, esperar o sinal de término do multiplicador antes de capturar um novo valor da memória,
sem assumir um número fixo de ciclos.
2.1 Diagrama de blocos (visão geral)
| Bloco  | Tipo  | Função  |
| ------ | ----- | ------- |
memoria  Operativa  RAM síncrona 16 × 8 bits. Escrita na fase de programação;
leitura na fase de execução.
reg_dado (RB)  Operativa  Registrador de 8 bits que armazena o byte lido da memória;
expõe RB(7 downto 4) (nibble alto) e RB(3 downto 0)
(nibble baixo).
contador_end  Operativa  Contador de endereços de 4 bits (0 a 15), com incremento e
zeramento controlados pela UC.
mss_bo  Operativa  Parte operativa do multiplicador por somas sucessivas
(registradores AR, BR, ACC, somador, subtrator, comparadores
=0).
| mss_bc  | Controle  |     |
| ------- | --------- | --- |
Máquina de estados do MSS (Idle, S1, done), conforme Anexo
A. Pode ser integrada à UC principal, desde que documentado.
uc_calc  Controle  Máquina de estados principal: sequencia programação, leitura,
desmembramento, disparo do MSS, espera e avanço de
endereço.
calculadora (top)  Integração  Entidade de topo que instancia e interconecta todos os blocos
(descrição estrutural).

3. Especificação dos Módulos
3.1 Memória síncrona
•  Capacidade de 16 posições, cada uma com 1 byte (8 bits); endereço de 4 bits.
•  Totalmente síncrona: tanto a escrita quanto a leitura ocorrem na borda de subida de clk.
•  Escrita: quando we = '1', o dado din é gravado na posição addr na borda de subida do
clock.
•  Leitura: o dado da posição addr é registrado em dout na borda de subida do clock, portanto
o dado só estará disponível um ciclo após o endereço ser apresentado. A UC deve prever
esse estado de espera.
•  Deve ser descrita como entidade independente, com os genéricos (ou constantes) de largura
de dado e de endereço.
| Porta  | Dir.  Largura  | Descrição         |
| ------ | -------------- | ----------------- |
| clk    | in  1          | Clock do sistema  |
reset
|     | in  1  | Reset do sistema        |
| --- | ------ | ----------------------- |
| we  | in  1  | Habilitação de escrita  |
addr
|       | in  4   | Endereço da posição (0 a 15)  |
| ----- | ------- | ----------------------------- |
| din   | in  8   | Dado a ser escrito            |
| dout  | out  8  | Dado lido (registrado)        |

Projeto de Sistemas Digitais – Página 2

3.2 Registrador de dado e desmembramento em nibbles
O byte lido da memória deve ser carregado em um registrador de 8 bits (RB), com sinal de carga
ld_rb gerado pela UC. O desmembramento é feito por simples atribuição de faixas de bits (sem
lógica adicional):
• Nibble alto RB(7 downto 4) → operando A do MSS;
• Nibble baixo RB(3 downto 0) → operando B do MSS.
Como a parte operativa do MSS do Anexo A trabalha com operandos de 8 bits, cada nibble deve
ser estendido com zeros nos 4 bits mais significativos antes de ser entregue ao MSS (por exemplo,
"0000" & RB(7 downto 4)). O resultado R possui 8 bits, suficiente para o maior produto possível
(15 × 15 = 225).
3.3 Multiplicador por Somas Sucessivas (MSS)
O MSS deve ser implementado conforme o ASM, a parte operativa (BO) e a parte de controle (BC)
apresentados no Anexo A. Em resumo, o algoritmo carrega A em AR e B em BR, zera ACC e,
enquanto AR ≠ 0 e BR ≠ 0, executa ACC ← ACC + AR e BR ← BR − 1. Ao término, o resultado está
em ACC (saída R) e o sinal P vai a ‘1’ (multiplicação concluída).
O MSS deve ser descrito com BO e BC em entidades separadas. As interfaces externas mínimas
são:
Porta Dir. Largura Descrição
clk, rst in 1 Clock e reset
start in 1 Inicia a multiplicação (nível ‘1’ no estado Idle)
a, b in 8 Operandos (nibbles estendidos com zeros)
r out 8 Resultado da multiplicação (ACC)
p out 1 Sinaliza término da multiplicação (estado done)
3.4 Unidade de controle principal (FSM)
A unidade de controle da calculadora é uma máquina de estados que comanda a memória, o
contador de endereços, o registrador RB e o disparo do MSS. A tabela abaixo apresenta uma
sugestão de estados; o aluno pode propor outra organização, desde que justifique no relatório e
respeite o comportamento especificado na Seção 4.
Estado Ações / saídas Próximo estado
S_IDLE Aguarda start. Zera o contador de endereços. start = 1 → S_PROG
S_PROG Se data_valid = 1: we = 1, grava data_in 16 posições gravadas →
em addr. Incrementa o endereço. S_RD_ADDR; caso contrário
permanece
S_RD_ADDR Zera o contador de endereços e apresenta o → S_RD_WAIT
endereço à memória (we = 0).
S_RD_WAIT Espera de 1 ciclo da leitura síncrona da memória. → S_LD_RB
S_LD_RB ld_rb = 1: captura dout no registrador RB, → S_START_MSS
separando os nibbles A e B.
S_START_MSS Gera pulso start para o MSS com A e B → S_WAIT_MSS
estáveis.
Projeto de Sistemas Digitais – Página 3

Estado Ações / saídas Próximo estado
S_WAIT_MSS Aguarda o MSS; número de ciclos variável. p = 1 → S_OUT; caso contrário
permanece
S_OUT Captura r no registrador de saída e gera pulso → S_NEXT
result_valid.
S_NEXT Se endereço = 15: fim. Senão, incrementa o último → S_FIM; caso contrário
endereço. → S_RD_WAIT
S_FIM done = 1. Mantém o último resultado. start = 1 → S_IDLE
Observações importantes:
• A UC não deve assumir tempo fixo para a multiplicação: o avanço depende exclusivamente
do sinal de término do MSS.
• Atenção ao ciclo de latência da memória síncrona: o endereço deve ser estabilizado e o dado
só pode ser usado um ciclo depois.
• Quando o nibble A ou B for zero, o MSS termina sem realizar somas e o resultado deve ser 0;
a UC deve tratar este caso sem travar.
• Todas as saídas da UC devem estar completamente especificadas em todos os estados (sem
latches inferidos).
4. Interface e Comportamento do Sistema
4.1 Entidade de topo
Porta Dir. Largura Descrição
clk in 1 Clock do sistema (única fonte de clock, borda de subida)
rst in 1 Reset assíncrono, ativo em ‘1’: retorna a UC a S_IDLE e zera
registradores
start in 1 Inicia a fase de programação
data_valid in 1 Indica que data_in é válido e deve ser gravado (fase de
programação)
data_in in 8 Byte a ser gravado na memória
result out 8 Resultado da multiplicação do byte corrente
result_valid out 1 Pulso de 1 ciclo indicando que result é válido
addr_out out 4 Endereço do byte cujo produto está em result
prog_mode out 1 ‘1’ enquanto o sistema está na fase de programação
(aceitando dados)
done out 1 ‘1’ ao final do processamento das 16 posições
4.2 Sequência esperada de operação
1. Após o reset, o sistema fica em S_IDLE, com prog_mode = 0 e done = 0.
2. Com start = 1, o sistema entra na fase de programação (prog_mode = 1). A cada ciclo em
que data_valid = 1, o byte em data_in é gravado na posição corrente, e o endereço é
incrementado. Ciclos com data_valid = 0 não gravam nada.
Projeto de Sistemas Digitais – Página 4

3.  Concluída  a  16ª  gravação,  prog_mode  retorna  a  ‘0’  e  a  fase  de  execução  inicia
automaticamente, sem qualquer intervenção externa.
4.  Para cada posição (0 a 15): leitura da memória → carga em RB → desmembramento em
nibbles → multiplicação pelo MSS → apresentação de result com pulso em result_valid
e addr_out correspondente → leitura da próxima posição.
5.  Ao término da posição 15, done vai a ‘1’ e permanece até novo start ou rst.
4.3 Exemplo de funcionamento
A tabela abaixo mostra o conteúdo de algumas posições e o resultado esperado. O número de
iterações de soma é igual ao valor de B (ou zero, caso A ou B sejam zero), evidenciando a duração
variável da operação.
Byte  A (alto)  B (baixo)  Produto A × B  Resultado (hex)  Iterações de
soma
| 0x34  |     |     |      | 0x0C  |     |
| ----- | --- | --- | ---- | ----- | --- |
|       | 3   | 4   | 12   |       | 4   |
| 0xA5  | 10  | 5   | 50   | 0x32  | 5   |
| 0x07  | 0   | 7   | 0    | 0x00  | 0   |
| 0x20  | 2   | 0   | 0    | 0x00  | 0   |
| 0x11  | 1   | 1   | 1    | 0x01  | 1   |
| 0xFF  |     |     |      | 0xE1  |     |
|       | 15  | 15  | 225  |       | 15  |

5. Requisitos de Implementação em VHDL
•  Projeto hierárquico: cada bloco da Seção 2.1 deve ser uma entidade/arquitetura separada; a
entidade de topo deve ser puramente estrutural (instanciação e ligações).
•  Projeto totalmente síncrono, com um único clock e sensibilidade à borda de subida. Não é
permitido gerar clocks derivados por lógica combinacional.
•  A FSM da UC deve ser descrita com processos separados (registrador de estado, lógica de
próximo estado e lógica de saída) ou em estilo equivalente, de forma clara e legível.
6. Entregáveis
1.  Códigos-fonte  VHDL  de  todos  os  módulos  e testbenches,  organizados  em  uma  pasta
compactada (identificada pelos nomes dos autores).
2.  Relatório  (PDF),  contendo:  descrição  da  arquitetura;  diagrama  de  blocos  do  sistema;
diagrama de estados (ou ASM) da UC; tabela de saídas da UC por estado; decisões de projeto
e justificativas; descrição dos testes realizados; capturas de formas de onda comentadas
(programação,  uma  multiplicação  longa  e  uma  multiplicação  com  operando  zero);  e
conclusões.
3.  Apresentação do funcionamento em simulação ao professor.
|     |     |     |     |     |     |
| --- | --- | --- | --- | --- | --- |
Projeto de Sistemas Digitais – Página 5

Anexo A – Multiplicador por Somas Sucessivas (MSS)
Material de referência do professor Leonel Tedesco (UNISC), conforme slides de Projeto de
Sistemas Digitais. As figuras abaixo apresentam o ASM, a parte operativa (BO) e a parte de controle
(BC) do MSS.
A.1 Diagrama ASM – Multiplicador por Somas Sucessivas
Figura A.1 – ASM do Multiplicador por Somas Sucessivas
No estado Idle aguarda-se start. Ao receber start = 1 são executadas as inicializações P ← 0,
AR ← A, BR ← B e ACC ← 0. No estado S1, se AR = 0 ou BR = 0, faz-se R ← ACC e P ← 1 (estado
done); caso contrário, executa-se ACC ← ACC + AR e BR ← BR − 1, permanecendo em S1.
A.2 Parte operativa (BO)
Figura A.2 – Parte operativa do MSS
Projeto de Sistemas Digitais – Página 6

| Sinal  | Tipo            | Função                         |     |     |
| ------ | --------------- | ------------------------------ | --- | --- |
| A, B   | Entrada (dado)  | Operandos de entrada (8 bits)  |     |     |
LAR
|     | Controle (BC → BO)  | Carga do registrador AR com A  |     |     |
| --- | ------------------- | ------------------------------ | --- | --- |
LBR  Controle (BC → BO)  Carga do registrador BR com a saída do multiplexador MB
MB  Controle (BC → BO)  Seleciona a entrada de BR: 0 = B (carga inicial); 1 = saída do
subtrator (BR − 1)
LACC  Controle (BC → BO)  Carga do acumulador ACC com a saída do somador (ACC +
AR)
| Resetacc  | Controle (BC → BO)  | Zera o acumulador ACC  |     |     |
| --------- | ------------------- | ---------------------- | --- | --- |
| CAR       | Status (BO → BC)    | ‘1’ quando AR = 0      |     |     |
| CBR       | Status (BO → BC)    | ‘1’ quando BR = 0      |     |     |
R
|     | Saída (dado)  | Resultado (saída do acumulador ACC)  |     |     |
| --- | ------------- | ------------------------------------ | --- | --- |

A.3 Parte de controle (BC)

Figura A.3 – Máquina de estados de controle do MSS

| Transição  | Condição  | LAR  MB  | LBR  Resetacc  | LACC  P  |
| ---------- | --------- | -------- | -------------- | -------- |
Start = 0
| Idle → Idle  |                     | –  –  | –  –  | –  –  |
| ------------ | ------------------- | ----- | ----- | ----- |
| Idle → S1    | Start = 1           | 1  0  | 1  1  | 0  0  |
| S1 → S1      | CAR = 0 e CBR = 0   | 0  1  | 1  0  | 1  0  |
| S1 → done    | CAR = 1 ou CBR = 1  | 0  1  | 0  0  | 0  1  |
| done → Idle  | incondicional       | –  –  | –  –  | –  –  |

Nota: no diagrama, as saídas estão associadas às transições (modelo de Mealy). O aluno pode
implementá-las  dessa  forma  ou  convertê-las  para  um  modelo  de  Moore,  desde  que  o
comportamento funcional seja preservado e a escolha seja documentada no relatório.
Projeto de Sistemas Digitais – Página 7