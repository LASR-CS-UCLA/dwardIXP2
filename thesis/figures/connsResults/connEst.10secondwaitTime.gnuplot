# gnuplot input file

#set title "Good Connection Probability Distribution"
set ylabel "Average Number of Successful Connections"
set xlabel "Packet Rate (packets per second)"
#set xtics 1
#set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "connEstRates.10secondWaitTime.eps"


plot [-1000:41000] \
"connEst.10secondwaitTime.graphInput" using 1:2:3 title "512K" with yerrorbars
