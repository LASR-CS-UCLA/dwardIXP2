# gnuplot input file

set xlabel "Packet Size"
set ylabel "Percent Overhead"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 24
set output "proportionalOverhead.eps"

#set pointsize 0.5

set linestyle 33 lt 3 pt 3
set linestyle 34 lt 6 pt 6

plot \
"ixp/ixpOverhead.graphInput" using 1:3:4 title "IXP Dward" with yerrorbars ls 33, \
"ldward/ldwardOverhead.graphInput" using 1:3:4 title "Linux Dward" with yerrorbars ls 34
