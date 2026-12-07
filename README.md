# Unidade de Cálculo MSS – Trabalho Prático VHDL

UNISC – Projeto de Sistemas Digitais.

## O que é o projeto

É uma calculadora digital descrita em VHDL. Sua única operação é multiplicar os dois nibbles (4 bits cada) de cada byte guardado numa memória. O sistema funciona em duas fases:

1. **Programação:** 16 bytes vindos de fora são gravados numa RAM síncrona de 16 × 8 bits, um byte por ciclo em que `data_valid = 1`.
2. **Execução (automática):** a unidade de controle percorre as 16 posições. Para cada uma, lê o byte, carrega-o num registrador, separa o nibble alto (A) do nibble baixo (B) e calcula A × B com um **Multiplicador por Somas Sucessivas (MSS)**. O resultado sai em `result`, acompanhado de um pulso em `result_valid` e do endereço em `addr_out`. Ao fim das 16 posições, `done` vai a 1.

O MSS soma A ao acumulador B vezes, então o tempo de cada multiplicação depende dos dados: são 7 + B ciclos por byte, ou 7 se A ou B for zero. A unidade de controle não assume tempo fixo e só avança quando o MSS sinaliza o fim com `p = 1`.

### Arquivos

| Arquivo | Função |
|---|---|
| `memoria.vhd` | RAM síncrona 16 × 8 com leitura registrada (1 ciclo de latência) |
| `reg_dado.vhd` | Registrador de 8 bits com carga (usado como RB e como registrador do resultado) |
| `contador_end.vhd` | Contador de endereços 0–15 |
| `mss_bo.vhd` | Parte operativa do MSS (AR, BR, ACC, somador, subtrator, comparadores) |
| `mss_bc.vhd` | Parte de controle do MSS (FSM Idle, S1, done) |
| `mss.vhd` | Liga a BO e a BC do MSS |
| `uc_calc.vhd` | Unidade de controle principal (FSM) |
| `calculadora.vhd` | Entidade de topo, puramente estrutural |
| `calculadora_tb.vhd` | Testbench que se confere sozinho (16 produtos, ordem dos endereços, sinais de controle) |
| `simular.ps1` | Compila, simula e abre a forma de onda |
| `relatorio.pdf` | Relatório: arquitetura, diagramas, decisões, testes e formas de onda comentadas |
| `apresentacao.pdf` | Slides da apresentação |

## O que precisa para rodar

Tudo é gratuito. Os passos abaixo são para Windows.

### 1. MSYS2

Ambiente que fornece o GHDL e o GTKWave. Instale por https://www.msys2.org ou pelo comando:

```powershell
winget install MSYS2.MSYS2
```

Instale na pasta padrão, `C:\msys64`.

### 2. GHDL (simulador VHDL) e GTKWave (visualizador de formas de onda)

Abra o terminal **MSYS2 UCRT64** e rode:

```bash
pacman -S mingw-w64-ucrt-x86_64-ghdl-mcode mingw-w64-ucrt-x86_64-gtkwave
```

> Use o pacote **`ghdl-mcode`** e não o `ghdl-llvm`. O backend LLVM gera um `.exe` para cada simulação, e o *Smart App Control* do Windows 11 bloqueia esse executável sem assinatura de vez em quando: a simulação falha sem nenhuma mensagem. O mcode simula em memória e não tem esse problema.

### 3. Colocar as ferramentas no PATH

No PowerShell, rode uma vez:

```powershell
[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path','User') + ';C:\msys64\ucrt64\bin', 'User')
```

Feche e abra de novo o terminal (e o VS Code) e confira:

```powershell
ghdl --version
```

### 4. VS Code (opcional, para editar)

Instale o VS Code (https://code.visualstudio.com) e as extensões:

- **VHDL LS** (`hbohlin.vhdl-ls`): realce de sintaxe, erros e autocompletar.
- **TerosHDL** (`teros-technology.teroshdl`): ferramentas extras de HDL. Opcional.

```powershell
code --install-extension hbohlin.vhdl-ls
code --install-extension teros-technology.teroshdl
```

## Como rodar

Na pasta do projeto (fora de pastas temporárias):

```powershell
.\simular.ps1            # compila, simula e abre o GTKWave
.\simular.ps1 -SemOnda   # só compila e simula
```

O resultado esperado é uma linha por endereço, terminando com `fim da simulacao`:

```
calculadora_tb.vhd:76:13:@2225ns:(report note): end 0: 12
...
calculadora_tb.vhd:76:13:@10875ns:(report note): end 15: 64
calculadora_tb.vhd:60:9:@10950ns:(report note): fim da simulacao
```

Se algum resultado estiver errado, a simulação para com erro.

Se o PowerShell recusar o script por causa da política de execução, libere para a sessão atual:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

### Rodando sem o script

```powershell
ghdl -a -fsynopsys -fexplicit memoria.vhd reg_dado.vhd contador_end.vhd mss_bo.vhd mss_bc.vhd mss.vhd uc_calc.vhd calculadora.vhd calculadora_tb.vhd
ghdl -e -fsynopsys -fexplicit tb_calculadora
ghdl -r -fsynopsys -fexplicit tb_calculadora --wave=onda.ghw
gtkwave onda.ghw
```

As opções `-fsynopsys -fexplicit` são necessárias porque o código usa a biblioteca `IEEE.STD_LOGIC_unsigned`, a mesma dos exemplos da disciplina.

### Em outro simulador (ModelSim, Active-HDL, Quartus)

Compile os arquivos na ordem acima e simule a entidade `tb_calculadora` por cerca de 11 µs. Nesses simuladores não é preciso nenhuma opção extra.

### Sinais interessantes no GTKWave

- `tb_calculadora/dut/uc/estado`: estado da unidade de controle.
- `tb_calculadora/dut/mult/bc/estado`: estado do MSS.
- `tb_calculadora/dut/mult/bo/ar`, `br` e `acc`: registradores do MSS.
- `p`, `result`, `result_valid`, `addr_out`, `prog_mode` e `done`.

Os trechos mais ilustrativos são a programação (0–1,8 µs), a multiplicação longa de 0xFF (≈ 3,9–5,1 µs) e o operando zero 0x07 (≈ 2,8–3,2 µs).
