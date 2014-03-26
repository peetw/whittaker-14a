#!/usr/bin/env gnuplot

##################################################################################################################
# SETTINGS
##################################################################################################################

# Filenames and variables
DATA = "../data/~LWI-cauchy-pred.csv"

# CSV input
set datafile separator comma

# Plot options
set terminal pdfcairo monochrome enhanced dashed size 2.6,2.3 font "NimbusRomNo9L-Regu,18" fontscale 0.4
set xlabel "{/NimbusRomNo9L-ReguItal U} (m s^{-1})" offset 0,0.5
set ylabel "{/NimbusRomNo9L-ReguItal F} (N)" offset 1.5,0
set xrange [0:1]
set yrange [0:2]
set xtics 0.25 scale 0.5 font ",16"
set ytics scale 0.5 font ",16"
set bmargin 3
set style data linespoints
set pointsize 0.6
set key left Left reverse box lw 0.5 height 0.3 width -0.5 samplen 3 font ",16"


##################################################################################################################
# PLOT h12
##################################################################################################################

set output "../images/LWI-cauchy-pred-h12.pdf"
set label 1 "(a)" at screen 0.075,0.075 center font ",18"

plot	DATA index 0 u 1:2 t "Measured", \
		DATA index 0 u 1:3 lt 2 pt 4 t "Predicted", \
		DATA index 0 u 1:5 lt 3 pt 6 t "Classical"


##################################################################################################################
# PLOT h25
##################################################################################################################

set output "../images/LWI-cauchy-pred-h25.pdf"
set label 1 "(b)"

plot	DATA index 1 u 1:2 t "Measured", \
		DATA index 1 u 1:3 lt 2 pt 4 t "Predicted", \
		DATA index 1 u 1:5 lt 3 pt 6 t "Classical"
