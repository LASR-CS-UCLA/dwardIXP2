# commands used to create the throughput graph

# use the points 1 2 4 6 8 10 12 14 for non filled eps points
#  graphs look much better


set title "Throughput medians"
set key right bottom
#set xrange [-5:5]
#set yrange [0:40] 

set pointsize 2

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
"../throughput.medians.dat" using 1:2 title "ixpDwardNoFwd" with lines, \
"../throughput.medians.dat" using 1:4 title "crossover" with lines, \
"../throughput.medians.dat" using 1:5 title "crossoverFwd" with lines, \
"../throughput.medians.dat" using 1:6 title "linuxDwardFwd" with lines, \
"../throughput.medians.dat" using 1:7 title "ixpBridge" with lines


#"../throughput.medians.dat" using 1:3 title "ixpDwardFwd" with points pt 2, \
