# commands used to create the throughput graph

# use the points 1 2 4 6 8 10 12 14 for non filled eps points
#  graphs look much better


#set title "Throughput"
set key right bottom
set ylabel "Throughput (10^6 bits / second)"
set xlabel "Packet Size (Bytes)"
#set xrange [-5:5]
#set yrange [0:40] 

#set pointsize 2

set terminal postscript eps "Times-Roman" 24
set output "throughput.eps"

#set pointsize 0.5

set linestyle 33 lt 0 pt 3
set linestyle 34 lt 6 pt 6
set linestyle 35 lt 8 pt 8
set linestyle 36 lt 4 pt 10
set linestyle 37 lt 7 pt 12

# Actually Plot the Graph
# use this for points only
plot \
"idward.graphInput" using 1:2:3 title "iDward" with yerrorbars ls 33, \
"idward.graphInput" using 1:2 notitle with lines ls 33, \
"bridge.graphInput" using 1:2:3 title "ixp bridge" with yerrorbars ls 34, \
"bridge.graphInput" using 1:2 notitle with lines ls 34, \
"ldward.graphInput" using 1:2:3 title "lDward" with yerrorbars ls 35, \
"ldward.graphInput" using 1:2 notitle with lines ls 35, \
"fwd.graphInput" using 1:2:3 title "fwd" with yerrorbars ls 36, \
"fwd.graphInput" using 1:2 notitle with lines ls 36, \
"crossover.graphInput" using 1:2:3 title "crossover" with yerrorbars ls 37, \
"crossover.graphInput" using 1:2 notitle with lines ls 37

#"../throughput.medians.dat" using 1:6 title "linuxDwardFwd" with lines, \
#"../throughput.medians.dat" using 1:7 title "ixpBridge" with lines


#"../throughput.medians.dat" using 1:3 title "ixpDwardFwd" with points pt 2, \

