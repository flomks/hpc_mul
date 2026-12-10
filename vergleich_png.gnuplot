# Resolve files relative to the script passed to gnuplot or load.
last_sep = 0
do for [pos=1:strlen(ARG0)] {
    if (strstrt('/\\', ARG0[pos:pos]) > 0) { last_sep = pos }
}
plot_dir = (last_sep > 0 ? ARG0[1:last_sep] : '')

set terminal pngcairo size 1600,1000 enhanced font 'Arial,14'
set output (plot_dir . 'vergleich.png')
load (plot_dir . 'vergleich.gnuplot')
unset output
