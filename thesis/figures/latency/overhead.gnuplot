# commands used to create the latency graph

set title "Latency" 
#set xrange [-5:5]
set yrange [0:40] 


# Actually Plot the Graph 
#plot "lm.dat" using 1:2, "lm.dat" using 1:3, "lm.dat" using 1:4
#plot "lm.dat" using 1:5, "lm.dat" using 1:6
plot "lm.dat" using 1:7, "lm.dat" using 1:8

