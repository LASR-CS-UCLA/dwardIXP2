# gnuplot input file

set xlabel "Packet Size"
set ylabel "Difference (usec)"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "diffFromBaseline.eps"


plot \
"ixp/ixpDiffFromBaseline.graphInput" using 1:3:4 title "IXP Dward" with yerrorbars pt 3, \
"ldward/ldwardDiffFromBaseline.graphInput" using 1:3:4 title "Linux Dward" with yerrorbars pt 8
