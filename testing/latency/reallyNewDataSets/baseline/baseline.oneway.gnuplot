# gnuplot input file

set xlabel "Packet Size"
set ylabel "Absolute Latency (usec)"
#set xtics 1
#set ytics 0.1

set key bottom right

set terminal postscript eps "Times-Roman" 20
set output "baseline.oneway.eps"


plot \
"ixp/ixpBaseline.rtt.graphInput" using 1:4:5 title "IXP bridging" with yerrorbars pt 3, \
"linux/linuxBaseline.rtt.graphInput" using 1:4:5 title "Linux forwarding" with yerrorbars pt 8
