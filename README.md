# hpc_mul

Vergleich von sieben Varianten einer Matrix-Vektor-Multiplikation unter Windows.
Alle Programme verwenden C17, double-Werte und N = 1 bis 200.
Kompiliert wird mit **-O0**, damit die manuellen Aenderungen verglichen werden.

| Datei | Variante | Messdatei |
| --- | --- | --- |
| main.c | Normal | normal.txt |
| main_unrolling.c | Vierfaches Loop Unrolling mit Restschleife | unrolling.txt |
| main_register.c | Loop Unrolling und register fuer i, j und die lokale Zeilensumme | register.txt |
| main_alignment.c | Register-Version mit 32-Byte-Alignment und Zeilen-Padding | alignment.txt |
| main_simd.c | AVX mit ausgerichteten Matrixzeilen und skalarer Restschleife | simd.txt |
| main_fma.c | Gleiche SIMD-Version mit FMA im Vektorblock | fma.txt |
| main_zeros.c | AVX mit FMA und Zero-Masking fuer den Restblock | zeros.txt |

SIMD, FMA und Zero-Masking behalten das Zeilenlayout der Alignment-Version bei.
main_zeros.c verwendet ausgerichtete Loads fuer volle Viererbloecke und
_mm256_maskload_pd fuer die verbleibenden ein bis drei Elemente beider Operanden.
Inaktive Lanes werden nicht gelesen und im Register auf null gesetzt.
Zeilen-Padding dient nur dem Alignment; es wird weder initialisiert noch gelesen.
register ist ein Compilerhinweis
und garantiert keine Registerbelegung.

## 1. Voraussetzungen

- Windows mit PowerShell
- MinGW-w64 GCC mit winpthreads, hier unter C:\msys64\ucrt64\bin
- Fuer den gezeigten SIMD-Build eine CPU und ein Betriebssystem mit AVX2-Unterstuetzung
- Fuer die FMA- und Zero-Masking-Version zusaetzlich eine CPU mit FMA-Unterstuetzung
- gnuplot fuer die Diagramme
- Git fuer das Hochladen auf GitHub

Gnuplot bei Bedarf installieren:

```powershell
winget install --id gnuplot.gnuplot -e
```

Alle folgenden Befehle im Projektordner ausfuehren:

```powershell
cd V:\wise2027\hpc\mul
$env:PATH = 'C:\msys64\ucrt64\bin;C:\Program Files\gnuplot\bin;' + $env:PATH
```

Bei einem anderen Installationsort die Pfade anpassen. Die PATH-Aenderung gilt
fuer die aktuelle PowerShell-Sitzung.

## 2. Alle Varianten kompilieren

```powershell
gcc -std=c17 -O0 main.c -o mul.exe -lwinpthread
gcc -std=c17 -O0 main_unrolling.c -o mul_unrolling.exe -lwinpthread
gcc -std=c17 -O0 main_register.c -o mul_register.exe -lwinpthread
gcc -std=c17 -O0 main_alignment.c -o mul_alignment.exe -lwinpthread
gcc -std=c17 -O0 -mavx2 main_simd.c -o mul_simd.exe -lwinpthread
gcc -std=c17 -O0 -mavx2 -mfma main_fma.c -o mul_fma.exe -lwinpthread
gcc -std=c17 -O0 -mavx2 -mfma main_zeros.c -o mul_zeros.exe -lwinpthread
```

-lwinpthread stellt unter MinGW-w64 die verwendete Funktion
clock_gettime(CLOCK_MONOTONIC) bereit. -mavx2 erlaubt die SIMD-Intrinsics;
-O0 bleibt auch bei dieser Version aktiv.
main_fma.c ersetzt nur die SIMD-Multiplikation und Addition durch
_mm256_fmadd_pd. Dafuer sind -mfma und eine CPU mit FMA-Unterstuetzung erforderlich.
Die skalare Restschleife und die Messmethode bleiben gleich.

Nach Aenderungen am Quellcode muss die betreffende EXE neu kompiliert werden.
In CLion das CMake-Projekt mit einer MinGW-Toolchain laden. Die sieben Programme
sind als separate CMake-Ziele eingerichtet, jeweils mit -O0.

## 3. Ausfuehren und Messwerte speichern

Die folgenden Befehle nacheinander in derselben PowerShell ausfuehren.
Nicht mehrere Benchmarks gleichzeitig starten.
Vorhandene Messdateien werden ueberschrieben.

```powershell
.\mul.exe | Set-Content -Encoding ascii normal.txt
.\mul_unrolling.exe | Set-Content -Encoding ascii unrolling.txt
.\mul_register.exe | Set-Content -Encoding ascii register.txt
.\mul_alignment.exe | Set-Content -Encoding ascii alignment.txt
.\mul_simd.exe | Set-Content -Encoding ascii simd.txt
.\mul_fma.exe | Set-Content -Encoding ascii fma.txt
.\mul_zeros.exe | Set-Content -Encoding ascii zeros.txt
```

Jede Zeile enthaelt zwei Spalten: Matrixdimension N und MFLOPS.
Die Ausgabe wird in Dateien umgeleitet; im Terminal erscheinen keine Messwerte.

In PowerShell 7 funktioniert alternativ auch die kurze Umleitung:

```powershell
.\mul.exe > normal.txt
.\mul_unrolling.exe > unrolling.txt
.\mul_register.exe > register.txt
.\mul_alignment.exe > alignment.txt
.\mul_simd.exe > simd.txt
.\mul_fma.exe > fma.txt
.\mul_zeros.exe > zeros.txt
```

Die erste Variante mit Set-Content funktioniert auch in Windows PowerShell 5.1.
Dort schreibt > normalerweise UTF-16, was bei gnuplot zu
"Skipping data file with no valid points" fuehren kann.

## 4. Alle Kurven in gnuplot anzeigen

Direkt aus PowerShell:

```powershell
& 'C:\Program Files\gnuplot\bin\gnuplot.exe' -persist vergleich.gnuplot
```

Oder gnuplot interaktiv starten:

```powershell
& 'C:\Program Files\gnuplot\bin\gnuplot.exe'
```

Danach nur diese Zeile in gnuplot eingeben:

```gnuplot
load 'vergleich.gnuplot'
```

Alle Plot-Skripte finden die Messdateien relativ zum eigenen Skriptpfad.
Auch der PNG-Export schreibt vergleich.png in diesen Ordner.
Aus einem anderen Verzeichnis z. B. `load '../mul/vergleich_50.gnuplot'` verwenden.

## 5. PNG erstellen und oeffnen

In PowerShell im Projektordner:

```powershell
& 'C:\Program Files\gnuplot\bin\gnuplot.exe' vergleich_png.gnuplot
Start-Process .\vergleich.png
```

Das Diagramm wird als vergleich.png mit 1600 x 1000 Pixeln gespeichert.
Es zeigt alle sieben Messreihen ohne Glaettung, FMA als graue Linie.
vergleich_vor_alignment_simd.png bewahrt das vorherige Diagramm mit der
damaligen SIMD-Version. Fuer den aktuellen SIMD-Vergleich simd.txt, zeros.txt und fma.txt
mit den obigen Befehlen erzeugen.

## Warum die SIMD-Kurven bei kleinen N schwanken

AVX verarbeitet vier double-Werte auf einmal. Bei N = 8 passen zwei volle
Vektoren in jede Zeile. Bei N = 9 kommt ein einzelnes Element hinzu. SIMD und
FMA berechnen diesen Rest skalar; Zero-Masking verwendet einen maskierten
Vektorblock. Das Padding richtet den Start jeder Zeile aus. Die Rechnung
umfasst weiterhin genau N Werte. Deshalb kann der Durchsatz bei N = 8
hoeher sein als bei N = 9, auch bei stabiler Zeitmessung. Der Ausschnitt
vergleich_50.gnuplot zeigt diese kleinen Dimensionen im Detail.

## Zeitmessung

Die Programme messen mit struct timespec und clock_gettime(CLOCK_MONOTONIC).
Sekunden und Nanosekunden werden wie in Realisierung II der Vorlesung
subtrahiert und normalisiert.

Fuer jedes N wird die Wiederholungszahl verdoppelt, bis ein Messblock mindestens
200 ms dauert. Kleine Matrizen werden dadurch oft, grosse Matrizen seltener
berechnet. Die 200 ms sind eine gewaehlte Messdauer, keine Vorgabe der Folien.
Alle Bloecke dieser Vorbereitung dienen nur zur Wahl der Wiederholungszahl
und zum Aufwaermen. Anschliessend werden neun weitere Messbloecke mit derselben
festen Wiederholungszahl ausgefuehrt. Alle Berechnungen und Zeiten dieser neun
Messbloecke gehen gemeinsam in das Ergebnis fuer das jeweilige N ein.

Mittlere Zeit pro Multiplikation = Summe der neun Blockzeiten / Summe ihrer Wiederholungszahlen.
Die Messung dauert dadurch pro N typischerweise mindestens etwa 2 Sekunden
inklusive Vorbereitung; ein vollstaendiger Durchlauf dauert entsprechend laenger.
MFLOPS = (2 * N * N) / (mittlere Zeit in Sekunden * 1000000).

Initialisierung und Speicheranforderung liegen ausserhalb der Messung.
Jede Wiederholung verwendet denselben Eingabevektor x. Das Ergebnis wird nicht
als naechster Eingabevektor zurueckgefuehrt.
Hintergrundlast und wechselnder CPU-Takt koennen trotz Mittelwertbildung zu
Schwankungen fuehren. Ein hoeherer Optimierungsschritt garantiert keinen Speedup.

## 6. Auf GitHub bereitstellen

Das Repository https://github.com/flomks/hpc_mul muss auf GitHub bereits existieren
und fuer den ersten Push leer sein. Git muss mit deinem GitHub-Konto authentifiziert sein.

Einmalig im Projektordner ausfuehren. Die Dateiliste nimmt bewusst keine EXE-Dateien,
Build-Ordner oder temporaeren Dateien auf:

```powershell
git init
git add README.md CMakeLists.txt main.c main_unrolling.c main_register.c main_alignment.c main_simd.c main_zeros.c main_fma.c vergleich.gnuplot vergleich_png.gnuplot
git add normal.txt unrolling.txt register.txt alignment.txt simd.txt zeros.txt fma.txt vergleich.png
git commit -m "Add C17 matrix-vector benchmarks and results"
git branch -M main
git remote add origin https://github.com/flomks/hpc_mul.git
git push -u origin main
```

Fuer spaetere Aenderungen nur die geaenderten Dateien hinzufuegen, zum Beispiel:

```powershell
git add README.md
git commit -m "Update benchmark instructions"
git push
```

Auf einem anderen Rechner herunterladen:

```powershell
git clone https://github.com/flomks/hpc_mul.git
cd hpc_mul
```

Danach die lokalen Pfade wie oben beschrieben anpassen und kompilieren.
