# gnuplot input file

# gnuplot input file
#set title "Good Connection Probability Distribution"
set ylabel "Probability"
set xlabel "Number of Successfully Established Connections"
set xtics 1
set ytics 0.1

set terminal postscript eps "Times-Roman" 20
set output "randomConnDist.eps"

plot [] [0:1] \
"randomConnDist" using 1:2 title "100 pkts/sec" with linespoints pt 6, \
"randomConnDist" using 1:3 title "500 pkts/sec" with linespoints pt 8, \
"randomConnDist" using 1:4 title "1000 pkts/sec" with linespoints pt 10, \
"randomConnDist" using 1:5 title "5000 pkts/sec" with linespoints pt 2, \
"randomConnDist" using 1:6 title "5000 pkts/sec" with linespoints pt 12

set terminal x11
