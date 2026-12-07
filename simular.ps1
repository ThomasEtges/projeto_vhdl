# Compila e simula a calculadora com GHDL e abre a forma de onda no GTKWave.
# Uso: .\simular.ps1            (simula e abre o GTKWave)
#      .\simular.ps1 -SemOnda   (só simula)
param([switch]$SemOnda)
Set-Location $PSScriptRoot

$fontes = 'memoria.vhd', 'reg_dado.vhd', 'contador_end.vhd', 'mss_bo.vhd', 'mss_bc.vhd',
          'mss.vhd', 'uc_calc.vhd', 'calculadora.vhd', 'calculadora_tb.vhd'

# -fsynopsys -fexplicit: necessários para IEEE.STD_LOGIC_unsigned (mesma biblioteca dos exemplos do professor)
ghdl -a -fsynopsys -fexplicit $fontes
if ($LASTEXITCODE) { Write-Host 'FALHA na compilacao (ghdl -a)'; exit 1 }
ghdl -e -fsynopsys -fexplicit tb_calculadora
if ($LASTEXITCODE) { Write-Host 'FALHA na elaboracao (ghdl -e): tb_calculadora.exe ainda em uso? tente de novo'; exit 1 }
# --assert-level=error: qualquer assert com severity error encerra a simulação com falha
# --ieee-asserts=disable-at-0: ignora avisos de 'U' no instante 0, antes do reset
ghdl -r -fsynopsys -fexplicit tb_calculadora --wave=onda.ghw --assert-level=error --ieee-asserts=disable-at-0
if ($LASTEXITCODE) { Write-Host 'FALHA na simulacao (ghdl -r): assert falhou, onda.ghw aberto no GTKWave ou .exe bloqueado pelo Windows (evite pastas temporarias)'; exit 1 }

if (-not $SemOnda) { gtkwave onda.ghw }
