# Resolve files relative to the script passed to gnuplot or load.
last_sep = 0
do for [pos=1:strlen(ARG0)] {
    if (strstrt('/\\', ARG0[pos:pos]) > 0) { last_sep = pos }
}
plot_dir = (last_sep > 0 ? ARG0[1:last_sep] : '')

set xlabel 'Matrixdimension N'
set ylabel 'MFLOPS'
set grid
set title 'Matrix-Vektor-Multiplikation (C17, -O0)'
set key outside bottom center horizontal maxrows 2

set xrange [1:200]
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

plot (plot_dir . 'normal_2.txt') using 1:2 with lines title 'Normal', \
     (plot_dir . 'unrolling_2.txt') using 1:2 with lines title 'Loop Unrolling', \
     (plot_dir . 'register_2.txt') using 1:2 with lines title 'Register', \
     (plot_dir . 'alignment_2.txt') using 1:2 with lines title 'Alignment', \
     (plot_dir . 'simd_2.txt') using 1:2 with lines title 'SIMD (AVX)', \
     (plot_dir . 'fma_2.txt') using 1:2 with lines lt 7 title 'SIMD (AVX) mit FMA', \
     (plot_dir . 'zeros_2.txt') using 1:2 with lines lt 6 title 'SIMD (AVX) mit FMA + Zero-Masking'

