# gnuplot input file

set xlabel "Packet Size"
set ylabel "Difference (usec)"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "diffFromBaseline.oneway.eps"

set key bottom right 

plot [] [0:] \
"ixp/ixpDiffFromBaseline.rtt.graphInput" using 1:5:6 title "IXP Dward" with yerrorbars pt 3, \
"ldward/ldwardDiffFromBaseline.rtt.graphInput" using 1:5:6 title "Linux Dward" with yerrorbars pt 8
