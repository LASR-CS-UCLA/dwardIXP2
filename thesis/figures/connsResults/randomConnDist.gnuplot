# gnuplot input file

# gnuplot input file
#set title "Good Connection Probability Distribution"
set ylabel "Probability"
set xlabel "Number of Successfully Established Connections"
set xtics 1
set ytics 0.1

set linestyle 33 lt 0 pt 3
set linestyle 34 lt 6 pt 6
set linestyle 35 lt 8 pt 8
set linestyle 36 lt 4 pt 10
set linestyle 37 lt 7 pt 12

set terminal postscript eps "Times-Roman" 24
set output "randomConnDist.eps"


plot [] [0:1] \
"randomConnDist" using 1:2 title "100 pkts/sec" with linespoints ls 33, \
"randomConnDist" using 1:3 title "500 pkts/sec" with linespoints ls 34, \
"randomConnDist" using 1:4 title "1000 pkts/sec" with linespoints ls 35, \
"randomConnDist" using 1:5 title "5000 pkts/sec" with linespoints ls 36, \
"randomConnDist" using 1:6 title "5000 pkts/sec" with linespoints ls 37

set terminal x11
