cd 'V:/wise2027/hpc/mul'

set xlabel 'Matrixdimension N'
set ylabel 'MFLOPS'
set grid
set title 'Matrix-Vektor-Multiplikation (C17, -O0)'
set key top right

set xrange [1:500]
set logscale y
set format y "10^{%L}"

set linetype 1 linecolor rgb '#555555'
set linetype 2 linecolor rgb '#009E73'
set linetype 3 linecolor rgb '#0072B2'
set linetype 4 linecolor rgb '#CC79A7'
set linetype 5 linecolor rgb '#D55E00'

plot 'normal.txt' using 1:2 with lines title 'Normal', \
     'unrolling.txt' using 1:2 with lines title 'Loop Unrolling', \
     'register.txt' using 1:2 with lines title 'Register', \
     'alignment.txt' using 1:2 with lines title 'Alignment', \
     'simd.txt' using 1:2 with lines title 'SIMD (AVX)'