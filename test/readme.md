# hpc_mul

Vergleich von sechs Varianten einer Matrix-Vektor-Multiplikation unter Windows.
Alle Programme verwenden C17, `double`-Werte und N = 1 bis 500.
Kompiliert wird mit **-O0**, damit die manuellen Änderungen verglichen werden.

| Datei | Variante | Messdatei |
| --- | --- | --- |
| `main.c` | Normal | `normal.txt` |
| `main_unrolling.c` | Vierfaches Loop Unrolling mit Restschleife | `unrolling.txt` |
| `main_register.c` | Loop Unrolling und `register` für `i` und `j` | `register.txt` |
| `main_alignment.c` | Register-Version mit 32-Byte-Alignment und Zeilen-Padding | `alignment.txt` |
| `main_simd.c` | AVX mit kompakter Matrix und skalarer Restschleife | `simd.txt` |
| `main_zeros.c` | AVX mit Null-Padding und durchgängigen Viererblöcken | `zeros.txt` |

`main_simd.c` speichert N Werte pro Zeile und lädt die Matrix mit `loadu`.
`main_zeros.c` füllt Matrixzeilen und Eingabevektor bis zum nächsten Vielfachen
von vier mit Nullen auf und verwendet ausgerichtete Loads.
`register` ist ein Compilerhinweis und garantiert keine Registerbelegung.

## 1. Versionen überprüfen

Voraussetzungen: Windows mit PowerShell, GCC mit winpthreads, gnuplot sowie eine CPU und ein Betriebssystem mit AVX2-Unterstützung.
GCC und gnuplot sind bereits im PATH eingerichtet. Auf diesem Rechner wurden GCC 13.2.0 und gnuplot 6.0.4 erkannt.

```sh
gcc --version
gnuplot --version
```

In CLion ist PowerShell als Standard-Terminal eingestellt. Die Codeblöcke sind bewusst mit `sh` gekennzeichnet, damit CLion die grünen Ausführungspfeile erkennt. Sie sind nicht für Bash gedacht.

## 2. Alles kompilieren, O0


```sh
& {
    $ErrorActionPreference = 'Stop'
    Set-Location 'X:\Bildung\THM\HPC\flo'

    # Feste Arbeitsverzeichnisse in gnuplot-Skripten deaktivieren
    foreach ($file in @('vergleich.gnuplot', 'vergleich_png.gnuplot')) {
        $path = (Resolve-Path -LiteralPath $file).Path
        $content = [System.IO.File]::ReadAllText($path)
        $updated = $content -replace '(?m)^([ \t]*cd[ \t]+[^\r\n]*)', '# $1'
        if ($updated -cne $content) {
            [System.IO.File]::WriteAllText($path, $updated, [System.Text.UTF8Encoding]::new($false))
        }
    }

    # Alle sechs Varianten kompilieren
    gcc -std=c17 -O0 main.c -o mul.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main.c fehlgeschlagen' }
    gcc -std=c17 -O0 main_unrolling.c -o mul_unrolling.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_unrolling.c fehlgeschlagen' }
    gcc -std=c17 -O0 main_register.c -o mul_register.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_register.c fehlgeschlagen' }
    gcc -std=c17 -O0 main_alignment.c -o mul_alignment.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_alignment.c fehlgeschlagen' }
    gcc -std=c17 -O0 -mavx2 main_simd.c -o mul_simd.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_simd.c fehlgeschlagen' }
    #gcc -std=c17 -O0 -mavx2 main_zeros.c -o mul_zeros.exe -lwinpthread
    gcc -std=c17 -O0 -mavx2 -mfma main_zeros.c -o mul_zeros.exe -lwinpthread
    
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_zeros.c fehlgeschlagen' }
    gcc -std=c17 -O0 -mavx2 -mfma main_fma.c -o mul_fma.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_fma.c fehlgeschlagen' }

    # Benchmarks nacheinander ausführen
    Write-Host 'Messung: Normal'
    .\mul.exe | Set-Content -Encoding ascii normal.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Normal fehlgeschlagen' }
    Write-Host 'Messung: Unrolling'
    .\mul_unrolling.exe | Set-Content -Encoding ascii unrolling.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Unrolling fehlgeschlagen' }
    Write-Host 'Messung: Register'
    .\mul_register.exe | Set-Content -Encoding ascii register.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Register fehlgeschlagen' }
    Write-Host 'Messung: Alignment'
    .\mul_alignment.exe | Set-Content -Encoding ascii alignment.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Alignment fehlgeschlagen' }
    Write-Host 'Messung: SIMD'
    .\mul_simd.exe | Set-Content -Encoding ascii simd.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung SIMD fehlgeschlagen' }
    Write-Host 'Messung: Zeros'
    .\mul_zeros.exe | Set-Content -Encoding ascii zeros.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Zeros fehlgeschlagen' }
    .\mul_fma.exe | Set-Content -Encoding ascii fma.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung fma fehlgeschlagen' }

    # PNG erstellen und öffnen
    gnuplot vergleich_png.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'PNG-Erstellung fehlgeschlagen' }
    Start-Process .\vergleich.png

    # Interaktives Diagramm anzeigen
    gnuplot -persist vergleich.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'Diagrammanzeige fehlgeschlagen' }
}
```

## 2. Alles kompilieren, O1


```sh
& {
    $ErrorActionPreference = 'Stop'
    Set-Location 'Z:\Bildung\THM\HPC\flo'

    # Feste Arbeitsverzeichnisse in gnuplot-Skripten deaktivieren
    foreach ($file in @('vergleich.gnuplot', 'vergleich_png.gnuplot')) {
        $path = (Resolve-Path -LiteralPath $file).Path
        $content = [System.IO.File]::ReadAllText($path)
        $updated = $content -replace '(?m)^([ \t]*cd[ \t]+[^\r\n]*)', '# $1'
        if ($updated -cne $content) {
            [System.IO.File]::WriteAllText($path, $updated, [System.Text.UTF8Encoding]::new($false))
        }
    }

    # Alle sechs Varianten kompilieren
    gcc -std=c17 -O1 main.c -o mul.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main.c fehlgeschlagen' }
    gcc -std=c17 -O1 main_unrolling.c -o mul_unrolling.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_unrolling.c fehlgeschlagen' }
    gcc -std=c17 -O1 main_register.c -o mul_register.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_register.c fehlgeschlagen' }
    gcc -std=c17 -O1 main_alignment.c -o mul_alignment.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_alignment.c fehlgeschlagen' }
    gcc -std=c17 -O1 -mavx2 main_simd.c -o mul_simd.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_simd.c fehlgeschlagen' }
    #gcc -std=c17 -O0 -mavx2 main_zeros.c -o mul_zeros.exe -lwinpthread
    gcc -std=c17 -O1 -mavx2 -mfma main_zeros.c -o mul_zeros.exe -lwinpthread
    
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_zeros.c fehlgeschlagen' }
    gcc -std=c17 -O1 -mavx2 -mfma main_fma.c -o mul_fma.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_fma.c fehlgeschlagen' }

    # Benchmarks nacheinander ausführen
    Write-Host 'Messung: Normal'
    .\mul.exe | Set-Content -Encoding ascii normal.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Normal fehlgeschlagen' }
    Write-Host 'Messung: Unrolling'
    .\mul_unrolling.exe | Set-Content -Encoding ascii unrolling.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Unrolling fehlgeschlagen' }
    Write-Host 'Messung: Register'
    .\mul_register.exe | Set-Content -Encoding ascii register.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Register fehlgeschlagen' }
    Write-Host 'Messung: Alignment'
    .\mul_alignment.exe | Set-Content -Encoding ascii alignment.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Alignment fehlgeschlagen' }
    Write-Host 'Messung: SIMD'
    .\mul_simd.exe | Set-Content -Encoding ascii simd.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung SIMD fehlgeschlagen' }
    Write-Host 'Messung: Zeros'
    .\mul_zeros.exe | Set-Content -Encoding ascii zeros.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Zeros fehlgeschlagen' }
    .\mul_fma.exe | Set-Content -Encoding ascii fma.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung fma fehlgeschlagen' }

    # PNG erstellen und öffnen
    gnuplot vergleich_png.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'PNG-Erstellung fehlgeschlagen' }
    Start-Process .\vergleich.png

    # Interaktives Diagramm anzeigen
    gnuplot -persist vergleich.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'Diagrammanzeige fehlgeschlagen' }
}
```


## 2. Alles kompilieren, O2


```sh
& {
    $ErrorActionPreference = 'Stop'
    Set-Location 'X:\Bildung\THM\HPC\flo'

    # Feste Arbeitsverzeichnisse in gnuplot-Skripten deaktivieren
    foreach ($file in @('vergleich.gnuplot', 'vergleich_png.gnuplot')) {
        $path = (Resolve-Path -LiteralPath $file).Path
        $content = [System.IO.File]::ReadAllText($path)
        $updated = $content -replace '(?m)^([ \t]*cd[ \t]+[^\r\n]*)', '# $1'
        if ($updated -cne $content) {
            [System.IO.File]::WriteAllText($path, $updated, [System.Text.UTF8Encoding]::new($false))
        }
    }

    # Alle sieben Varianten mit -O2 kompilieren
    gcc -std=c17 -O2 main.c -o mul.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main.c fehlgeschlagen' }

    gcc -std=c17 -O2 main_unrolling.c -o mul_unrolling.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_unrolling.c fehlgeschlagen' }

    gcc -std=c17 -O2 main_register.c -o mul_register.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_register.c fehlgeschlagen' }

    gcc -std=c17 -O2 main_alignment.c -o mul_alignment.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_alignment.c fehlgeschlagen' }

    gcc -std=c17 -O2 -mavx2 main_simd.c -o mul_simd.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_simd.c fehlgeschlagen' }

    gcc -std=c17 -O2 -mavx2 -mfma main_zeros.c -o mul_zeros.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_zeros.c fehlgeschlagen' }

    gcc -std=c17 -O2 -mavx2 -mfma main_fma.c -o mul_fma.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_fma.c fehlgeschlagen' }

    # Benchmarks nacheinander ausführen
    Write-Host 'Messung: Normal (-O2)'
    .\mul.exe | Set-Content -Encoding ascii normal.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Normal fehlgeschlagen' }

    Write-Host 'Messung: Unrolling (-O2)'
    .\mul_unrolling.exe | Set-Content -Encoding ascii unrolling.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Unrolling fehlgeschlagen' }

    Write-Host 'Messung: Register (-O2)'
    .\mul_register.exe | Set-Content -Encoding ascii register.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Register fehlgeschlagen' }

    Write-Host 'Messung: Alignment (-O2)'
    .\mul_alignment.exe | Set-Content -Encoding ascii alignment.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Alignment fehlgeschlagen' }

    Write-Host 'Messung: SIMD (-O2)'
    .\mul_simd.exe | Set-Content -Encoding ascii simd.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung SIMD fehlgeschlagen' }

    Write-Host 'Messung: Zeros (-O2)'
    .\mul_zeros.exe | Set-Content -Encoding ascii zeros.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Zeros fehlgeschlagen' }

    Write-Host 'Messung: FMA (-O2)'
    .\mul_fma.exe | Set-Content -Encoding ascii fma.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung FMA fehlgeschlagen' }

    # PNG erstellen und öffnen
    gnuplot vergleich_png.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'PNG-Erstellung fehlgeschlagen' }
    Start-Process .\vergleich.png

    # Interaktives Diagramm anzeigen
    gnuplot -persist vergleich.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'Diagrammanzeige fehlgeschlagen' }
}
```

## 2. Alles kompilieren, O3


```sh
& {
    $ErrorActionPreference = 'Stop'
    Set-Location 'X:\Bildung\THM\HPC\flo'

    # Feste Arbeitsverzeichnisse in gnuplot-Skripten deaktivieren
    foreach ($file in @('vergleich.gnuplot', 'vergleich_png.gnuplot')) {
        $path = (Resolve-Path -LiteralPath $file).Path
        $content = [System.IO.File]::ReadAllText($path)
        $updated = $content -replace '(?m)^([ \t]*cd[ \t]+[^\r\n]*)', '# $1'
        if ($updated -cne $content) {
            [System.IO.File]::WriteAllText($path, $updated, [System.Text.UTF8Encoding]::new($false))
        }
    }

    # Alle sechs Varianten kompilieren
    gcc -std=c17 -O3 main.c -o mul.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main.c fehlgeschlagen' }
    gcc -std=c17 -O3 main_unrolling.c -o mul_unrolling.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_unrolling.c fehlgeschlagen' }
    gcc -std=c17 -O3 main_register.c -o mul_register.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_register.c fehlgeschlagen' }
    gcc -std=c17 -O3 main_alignment.c -o mul_alignment.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_alignment.c fehlgeschlagen' }
    gcc -std=c17 -O3 -mavx2 main_simd.c -o mul_simd.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_simd.c fehlgeschlagen' }
    #gcc -std=c17 -O0 -mavx2 main_zeros.c -o mul_zeros.exe -lwinpthread
    gcc -std=c17 -O3 -mavx2 -mfma main_zeros.c -o mul_zeros.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_zeros.c fehlgeschlagen' }
    gcc -std=c17 -O3 -mavx2 -mfma main_fma.c -o mul_fma.exe -lwinpthread
    if ($LASTEXITCODE -ne 0) { throw 'Kompilierung main_fma.c fehlgeschlagen' }

    # Benchmarks nacheinander ausführen
    Write-Host 'Messung: Normal'
    .\mul.exe | Set-Content -Encoding ascii normal.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Normal fehlgeschlagen' }
    Write-Host 'Messung: Unrolling'
    .\mul_unrolling.exe | Set-Content -Encoding ascii unrolling.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Unrolling fehlgeschlagen' }
    Write-Host 'Messung: Register'
    .\mul_register.exe | Set-Content -Encoding ascii register.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Register fehlgeschlagen' }
    Write-Host 'Messung: Alignment'
    .\mul_alignment.exe | Set-Content -Encoding ascii alignment.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Alignment fehlgeschlagen' }
    Write-Host 'Messung: SIMD'
    .\mul_simd.exe | Set-Content -Encoding ascii simd.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung SIMD fehlgeschlagen' }
    Write-Host 'Messung: Zeros'
    .\mul_zeros.exe | Set-Content -Encoding ascii zeros.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung Zeros fehlgeschlagen' }
    .\mul_fma.exe | Set-Content -Encoding ascii fma.txt
    if ($LASTEXITCODE -ne 0) { throw 'Messung fma fehlgeschlagen' }

    # PNG erstellen und öffnen
    gnuplot vergleich_png.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'PNG-Erstellung fehlgeschlagen' }
    Start-Process .\vergleich.png

    # Interaktives Diagramm anzeigen
    gnuplot -persist vergleich.gnuplot
    if ($LASTEXITCODE -ne 0) { throw 'Diagrammanzeige fehlgeschlagen' }
}
```

`-lwinpthread` stellt in der verwendeten MinGW-w64-Umgebung die Zeitmessung mit `clock_gettime(CLOCK_MONOTONIC)` bereit. `-mavx2` erlaubt die SIMD-Intrinsics. Alle sechs Varianten werden mit `-O0` kompiliert.

Die sechs Messdateien enthalten jeweils N und MFLOPS. `Set-Content -Encoding ascii` funktioniert auch unter Windows PowerShell 5.1 und verhindert Probleme mit UTF-16-Dateien in gnuplot. Die Messwerte werden nicht im Terminal angezeigt; die Statusmeldungen zeigen die gerade laufende Variante an.

Das PNG `vergleich.png` hat laut ursprünglicher Projektbeschreibung 1600 × 1000 Pixel und zeigt alle sechs Messreihen ohne Glättung. `vergleich_vor_alignment_simd.png` bewahrt das vorherige Diagramm.

In CLion kann das CMake-Projekt weiterhin mit einer MinGW-Toolchain geladen werden. Laut ursprünglicher Projektbeschreibung sind fünf Programme als separate CMake-Ziele eingerichtet; die sechste Variante wird mit GCC gebaut. Der Block oben benötigt CMake nicht.

## Zeitmessung


Die Programme messen mit `struct timespec` und `clock_gettime(CLOCK_MONOTONIC)`.
Sekunden und Nanosekunden werden wie in Realisierung II der Vorlesung
subtrahiert und normalisiert.

Für jedes N wird die Wiederholungszahl verdoppelt, bis ein Messblock mindestens
70 ms dauert. Kleine Matrizen werden dadurch oft, große Matrizen seltener
berechnet. Die 70 ms sind eine gewählte Messdauer, keine Vorgabe der Folien.
Die kürzeren vorherigen Versuche dienen nur zur Wahl der Wiederholungszahl.

```text
Mittlere Zeit pro Multiplikation = Laufzeit des letzten Blocks / Wiederholungszahl
MFLOPS = (2 * N * N) / (mittlere Zeit in Sekunden * 1000000)
```

Initialisierung und Speicheranforderung liegen außerhalb der Messung.
Jede Wiederholung verwendet denselben Eingabevektor x. Das Ergebnis wird nicht
als nächster Eingabevektor zurückgeführt.
Hintergrundlast und wechselnder CPU-Takt können trotz Mittelwertbildung zu
Schwankungen führen. Ein höherer Optimierungsschritt garantiert keinen Speedup.

## Git und GitHub (optional)

Das ursprüngliche Repository ist [flomks/hpc_mul](https://github.com/flomks/hpc_mul). Git-Befehle sind bewusst nicht im automatischen Messablauf enthalten, damit keine Änderungen versehentlich hochgeladen werden. Vor einem Commit oder Push das Ziel-Repository und die geänderten Dateien überprüfen.
