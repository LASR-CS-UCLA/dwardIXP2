# gnuplot input file

set xlabel "Packet Size"
set ylabel "Difference (usec)"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "diffFromBaseline.oneway.eps"

set key bottom right 
#set pointsize 0.5

set linestyle 33 lt 3 pt 3
set linestyle 34 lt 6 pt 6

plot [] [0:] \
"ixpDiffFromBaseline.rtt.graphInput" using 1:5:6 title "IXP Dward" with yerrorbars ls 33, \
"ldwardDiffFromBaseline.rtt.graphInput" using 1:5:6 title "Linux Dward" with yerrorbars ls 34
