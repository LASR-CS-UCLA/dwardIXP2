# gnuplot input file


plot [-1000:41000] \
"connEstRates/connEst.new.512K.graphInput" using 1:2:3 title "512K" with yerrorbars pt 3, \
"connEstRates/connEst.new.128K.graphInput" using 1:2:3 title "128K" with yerrorbars pt 8, \
"connEstRates/connEst.new.32K.graphInput" using 1:2:3 title "32K" with yerrorbars pt 14, \
"connEstRates/connEst.new.0K.graphInput" using 1:2:3 title "0K" with yerrorbars pt 2