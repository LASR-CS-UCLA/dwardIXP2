# gnuplot input file

set xlabel "Packet Size"
set ylabel "Absolute Latency (usec)"
#set xtics 1
#set ytics 0.1

set key bottom right

set terminal postscript eps "Times-Roman" 20
set output "baseline.oneway.eps"

#set pointsize 0.5

set linestyle 33 lt 3 pt 3
set linestyle 34 lt 6 pt 6

plot \
"ixpBaseline.rtt.graphInput" using 1:4:5 title "IXP bridging" with yerrorbars ls 33, \
"linuxBaseline.rtt.graphInput" using 1:4:5 title "Linux forwarding" with yerrorbars ls 34
