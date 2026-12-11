$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:PATH = 'C:\msys64\ucrt64\bin;' + $env:PATH
if ((git -c "safe.directory=$($PSScriptRoot.Replace('\','/'))" branch --show-current) -ne 'ai/cumulative-simd-benchmarks') { throw 'Falscher Branch.' }
$varianten = 'normal','unrolling','register','alignment','simd','fma','zeros'
foreach ($name in $varianten) {
    $basis = if ($name -eq 'normal') { 'main' } else { "main_$name" }
    $exe = if ($name -eq 'normal') { 'mul.exe' } else { "mul_$name.exe" }
    $flags = @('-std=c17','-O0')
    if ($name -in 'simd','fma','zeros') { $flags += '-mavx2' }
    if ($name -in 'fma','zeros') { $flags += '-mfma' }
    Write-Host "Kompiliere $exe"
    gcc @flags "$basis.c" -o $exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw "Build fehlgeschlagen: $exe" }
}
foreach ($name in $varianten) {
    $exe = if ($name -eq 'normal') { 'mul.exe' } else { "mul_$name.exe" }
    Write-Host "Messe $name ..."
    $werte = & ".\$exe"
    if ($LASTEXITCODE -ne 0 -or $werte.Count -ne 200) { throw "Messung unvollstaendig: $name" }
    $werte | Set-Content -Encoding ascii "${name}_2.txt"
    Write-Host "Fertig: ${name}_2.txt"
}

