# gnuplot input file

set xlabel "Packet Size"
set ylabel "Absolute Latency (usec)"
#set xtics 1
#set ytics 0.1

set key bottom right

set terminal postscript eps "Times-Roman" 20
set output "baseline.rtt.eps"


plot \
"ixp/ixpBaseline.graphInput" using 1:2:3 title "IXP bridging" with yerrorbars pt 3, \
"linux/linuxBaseline.graphInput" using 1:2:3 title "Linux fowarding" with yerrorbars pt 8
