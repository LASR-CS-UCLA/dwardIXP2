# commands used to create the throughput graph

# use the points 1 2 4 6 8 10 12 14 for non filled eps points
#  graphs look much better


#set title "Throughput"
#set key right bottom
#set xrange [-5:5]
#set yrange [0:40] 

#set pointsize 2

set terminal postscript eps "Times-Roman" 20
set output "connHashInterations.all.eps"

# Actually Plot the Graphi
# use this for points only
#plot \
#"../throughput.medians.dat" using 1:2 title "ixpDwardNoFwd" with points pt 1, \
#"../throughput.medians.dat" using 1:4 title "crossover" with points pt 4, \
#"../throughput.medians.dat" using 1:5 title "crossoverFwd" with points pt 6, \
#"../throughput.medians.dat" using 1:6 title "linuxDwardFwd" with points pt 8, \
#"../throughput.medians.dat" using 1:7 title "ixpBridge" with points pt 10

# use this for lines
plot \
"iterations.1.graphInput" using 1:3 title "1 Interation" with linespoints pt 1, \
"iterations.10.graphInput" using 1:3 title "10 Interation" with linespoints pt 4, \
"iterations.20.graphInput" using 1:3 title "20 Interation" with linespoints pt 6, \
"iterations.30.graphInput" using 1:3 title "30 Interation" with linespoints pt 8, \
"iterations.50.graphInput" using 1:3 title "50 Interation" with linespoints pt 10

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

