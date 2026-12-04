cd 'V:/wise2027/hpc/mul'

set xlabel 'Matrixdimension N'
set ylabel 'MFLOPS'
set grid
set title 'Matrix-Vektor-Multiplikation (C17, -O0)'
set key top right

set xrange [1:500]
set logscale y
set format y "10^{%L}"

set linetype 1 linecolor rgb '#222222' linewidth 2
set linetype 2 linecolor rgb '#00845A' linewidth 2
set linetype 3 linecolor rgb '#0066CC' linewidth 2
set linetype 4 linecolor rgb '#A52B90' linewidth 2
set linetype 5 linecolor rgb '#D54315' linewidth 2
set linetype 6 linecolor rgb '#9A7200' linewidth 2 dashtype 2

plot 'normal.txt' using 1:2 with lines title 'Normal', \
     'unrolling.txt' using 1:2 with lines title 'Loop Unrolling', \
     'register.txt' using 1:2 with lines title 'Register', \
     'alignment.txt' using 1:2 with lines title 'Alignment', \
     'simd.txt' using 1:2 with lines title 'SIMD (AVX)', \
     'zeros.txt' using 1:2 with lines title 'SIMD (AVX) mit Null-Padding'
