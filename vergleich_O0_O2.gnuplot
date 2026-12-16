set xlabel 'Matrixdimension N'
set ylabel 'MFLOPS'
set grid
set title 'Matrix-Vektor-Multiplikation: Baseline vs. optimierte Variante'
set key top right

set xrange [1:100]
set logscale x

set linetype 1 linecolor rgb '#E53935' linewidth 2
set linetype 2 linecolor rgb '#00A6B2' linewidth 2

plot 'normal_O0.txt' using 1:2 with lines linetype 1 title 'Normal (Baseline, -O0)', \
     'zeros_O2.txt' using 1:2 with lines linetype 2 title 'SIMD (AVX) mit Zero Padding (-O2)'