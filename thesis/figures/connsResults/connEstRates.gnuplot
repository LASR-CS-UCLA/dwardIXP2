# gnuplot input file

#set title "Good Connection Probability Distribution"
set ylabel "Average Number of Successful Connections"
set xlabel "Packet Rate (Packets per second)"
#set xtics 1
#set ytics 0.1

set linestyle 33 lt 0 pt 3
set linestyle 34 lt 6 pt 6
set linestyle 35 lt 8 pt 8
set linestyle 36 lt 4 pt 10
set linestyle 37 lt 7 pt 12

set terminal postscript eps "Times-Roman" 24
set output "connEstRates.eps"


plot [-1000:21000] \
"connEstRates/connEst.new.512K.graphInput" using 1:2:3 title "512K" with yerrorbars ls 33, \
"connEstRates/connEst.new.128K.graphInput" using 1:2:3 title "128K" with yerrorbars ls 34, \
"connEstRates/connEst.new.32K.graphInput" using 1:2:3 title "32K" with yerrorbars ls 35, \
"connEstRates/connEst.new.0K.graphInput" using 1:2:3 title "0K" with yerrorbars ls 36