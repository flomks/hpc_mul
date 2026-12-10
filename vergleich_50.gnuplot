cd 'V:/wise2027/hpc/mul'

set xlabel 'Matrixdimension N'
set ylabel 'MFLOPS'
set grid
set title 'Matrix-Vektor-Multiplikation (C17, -O0)'
set key top right

set xrange [0:50]
set xtics 5
set mxtics 5
set logscale y
set format y "%.0f"
set ytics (100, 150, 200, 300, 500, 750, 1000, 1500, 2000, 3000, 5000)
set autoscale yfix

set linetype 1 linecolor rgb '#E53935' linewidth 2
set linetype 2 linecolor rgb '#00845A' linewidth 2
set linetype 3 linecolor rgb '#0066CC' linewidth 2
set linetype 4 linecolor rgb '#FF8C00' linewidth 2
set linetype 5 linecolor rgb '#FF1493' linewidth 2
set linetype 6 linecolor rgb '#00A6B2' linewidth 2 dashtype 1
set linetype 7 linecolor rgb '#808080' linewidth 2 dashtype 1

plot 'normal.txt' using 1:2 with lines title 'Normal', \
     'unrolling.txt' using 1:2 with lines title 'Loop Unrolling', \
     'register.txt' using 1:2 with lines title 'Register', \
     'alignment.txt' using 1:2 with lines title 'Alignment', \
     'simd.txt' using 1:2 with lines title 'SIMD (AVX)', \
     'fma.txt' using 1:2 with lines lt 7 title 'SIMD (AVX) mit FMA', \
     'zeros.txt' using 1:2 with lines lt 6 title 'SIMD (AVX) mit FMA + Zero-Masking'
