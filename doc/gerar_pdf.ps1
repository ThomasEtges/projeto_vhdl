# Regera as figuras de onda e os PDFs do relatório e da apresentação.
# Requer: simulação já feita (..\onda.ghw, gerada por ..\simular.ps1), Python, GHDL no PATH,
# Microsoft Edge e internet (os diagramas usam Mermaid via CDN).
# Uso: .\gerar_pdf.ps1 "Nome 1, Nome 2"   (opcional: preenche os autores)
param([string]$Autores)
Set-Location $PSScriptRoot

python -I gerar_ondas.py ..\onda.ghw .; if ($LASTEXITCODE) { exit 1 }

if ($Autores) {
    foreach ($f in 'relatorio.html', 'apresentacao.html') {
        $html = Get-Content $f -Raw -Encoding UTF8
        $html = $html -replace '<span id="autores">[^<]*</span>', "<span id=`"autores`">$Autores</span>"
        [IO.File]::WriteAllText("$PSScriptRoot\$f", $html)
    }
}

$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
foreach ($nome in 'relatorio', 'apresentacao') {
    $url = "file:///$($PSScriptRoot -replace '\\', '/')/$nome.html"
    & $edge --headless --disable-gpu --no-pdf-header-footer --run-all-compositor-stages-before-draw `
        --virtual-time-budget=20000 --print-to-pdf="$PSScriptRoot\$nome.pdf" $url 2>$null | Out-Null
}
Start-Sleep -Seconds 3   # o Edge headless termina de gravar o PDF em segundo plano

# pacote de entrega: pasta identificada pelos autores com fontes, testbench, script de simulação e PDFs
$nome = 'Trabalho_VHDL'
if ($Autores) { $nome += '_' + (($Autores -split ',' | ForEach-Object { $_.Trim() -replace '\s+', '_' }) -join '-') }
$pasta = Join-Path $env:TEMP $nome
Remove-Item $pasta -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $pasta | Out-Null
$vhd = 'memoria', 'reg_dado', 'contador_end', 'mss_bo', 'mss_bc', 'mss', 'uc_calc', 'calculadora', 'calculadora_tb'
Copy-Item ($vhd | ForEach-Object { "..\$_.vhd" }) $pasta
Copy-Item ..\simular.ps1, relatorio.pdf, apresentacao.pdf $pasta
Compress-Archive -Path $pasta -DestinationPath "..\$nome.zip" -Force
Remove-Item $pasta -Recurse -Force
Get-Item relatorio.pdf, apresentacao.pdf, "..\$nome.zip" | Select-Object Name, Length, LastWriteTime
