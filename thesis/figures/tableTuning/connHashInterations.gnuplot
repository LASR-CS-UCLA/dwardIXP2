# commands used to create the throughput graph

# use the points 1 2 4 6 8 10 12 14 for non filled eps points
#  graphs look much better


#set title "Throughput"
set xlabel "Packet Rate (Packets / second)"
set ylabel "Collisions"

set key top left Left reverse
#set xrange [-5:5]
#set yrange [0:40] 

#set pointsize 2

set terminal postscript eps "Times-Roman" 24
set output "connHashInterations.eps"

#set pointsize 0.5

set linestyle 33 lt 0 pt 3
set linestyle 34 lt 6 pt 6
set linestyle 35 lt 8 pt 8
set linestyle 36 lt 4 pt 10
set linestyle 37 lt 7 pt 12

# Actually Plot the Graphi

# use this for lines
plot \
"iterations.10.graphInput" using 1:3 title "10 Iterations" with linespoints ls 34, \
"iterations.20.graphInput" using 1:3 title "20 Iterations" with linespoints ls 35, \
"iterations.30.graphInput" using 1:3 title "30 Iterations" with linespoints ls 36, \
"iterations.50.graphInput" using 1:3 title "50 Iterations" with linespoints ls 37

#plot \
#"iterations.1.graphInput" using 1:3:4 title "1 Interation" with yerrorbars pt 1, \
#"iterations.10.graphInput" using 1:3:4 title "10 Interation" with yerrorbars pt 4, \
#"iterations.20.graphInput" using 1:3:4 title "20 Interation" with yerrorbars pt 6, \
#"iterations.30.graphInput" using 1:3:4 title "30 Interation" with yerrorbars pt 8, \
#"iterations.50.graphInput" using 1:3:4 title "50 Interation" with yerrorbars pt 10



#, \
#"../throughput.medians.dat" using 1:5 title "crossoverFwd" with lines, \
#"../throughput.medians.dat" using 1:6 title "linuxDwardFwd" with lines, \
#"../throughput.medians.dat" using 1:7 title "ixpBridge" with lines


#"../throughput.medians.dat" using 1:3 title "ixpDwardFwd" with points pt 2, \

