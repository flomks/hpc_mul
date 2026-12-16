$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot

try {
    # Baseline mit -O0 kompilieren
    gcc -std=c17 -O0 main.c -o mul_normal_O0.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung Normal fehlgeschlagen' }

    # Optimierte Variante mit -O2 kompilieren
    gcc -std=c17 -O2 -mavx2 -mfma main_zeros.c -o mul_zeros_O2.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung Zeros fehlgeschlagen' }

    # Benchmarks ausfuehren
    Write-Host 'Messung: Normal (-O0)'
    .\mul_normal_O0.exe | Set-Content -Encoding ascii normal_O0.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Normal fehlgeschlagen' }

    Write-Host 'Messung: Zeros (-O2)'
    .\mul_zeros_O2.exe | Set-Content -Encoding ascii zeros_O2.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Zeros fehlgeschlagen' }

    # PNG erstellen und oeffnen
    gnuplot -e "set terminal pngcairo size 1200,700; set output 'vergleich_O0_O2.png'" vergleich_O0_O2.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'PNG-Erstellung fehlgeschlagen' }

    Start-Process .\vergleich_O0_O2.png

    # Interaktives Diagramm anzeigen
    gnuplot -persist vergleich_O0_O2.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'Diagrammanzeige fehlgeschlagen' }
}
finally {
    Pop-Location
}