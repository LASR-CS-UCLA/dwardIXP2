# gnuplot input file

set xlabel "Packet Size"
set ylabel "Percent Overhead"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "proportionalOverhead.eps"


plot \
"ixp/ixpOverhead.graphInput" using 1:3:4 title "IXP Dward" with yerrorbars pt 3, \
"ldward/ldwardOverhead.graphInput" using 1:3:4 title "Linux Dward" with yerrorbars pt 8
