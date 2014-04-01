#!/usr/bin/env gnuplot

###############################################################################
# SETTINGS
###############################################################################

# Filenames and variables
FU_DATA = "../data/F-vs-U.csv"
PH_DATA = "../data/physical-properties.csv"
CD_DATA = "../data/~Cd-quasi-stiff.csv"
RES_FOL = "../data/~cauchy-reconf-EI25-fol.csv"
RES_DEFOL = "../data/~cauchy-reconf-EI25-defol.csv"

TMP = "tmp.dat"
HEADER = "# Ca (-),R (-)"

# CSV input
set datafile separator ","

# Functions for data fitting
RHO = 1000
min(x,y) = (x < y ? x : y)

specimen(i) = system(sprintf("awk -F, 'NR == 1 {print $%i}' %s", i, FU_DATA))
params(S) = (CD = Cd(S), AP = Ap(S), H = h(S), W = w(S), EI_25 = ei(S))
h(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $2}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))
w(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $3}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))
ei(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $6}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))

Ca(i,U) = (params(specimen(i)), (RHO * U**2 * AP * H * W) / EI_25)
R(i,U,F_meas) = (params(specimen(i)), F_meas / (0.5 * RHO * CD * AP * U**2))


###############################################################################
# FOLIATED
###############################################################################

RESULTS = "../data/~cauchy-reconf-EI25-fol.csv"

# Drag coefficient and projected area
Cd(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $2}' %s | sed 's/NULL/NaN/'", S, CD_DATA)))
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $4}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))

# Calculate values
set table RESULTS
splot for [i=1:21:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+1))) t specimen(i)
splot for [i=26:61:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+1))) t specimen(i)
splot for [i=66:156:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+1))) t specimen(i)
unset table

# Format output file
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.3f,%%.3f\\n\", $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, RESULTS, TMP, TMP, RESULTS))


###############################################################################
# DEFOLIATED
###############################################################################

RESULTS = "../data/~cauchy-reconf-EI25-defol.csv"

# Drag coefficient and projected area
Cd(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $3}' %s | sed 's/NULL/NaN/'", S, CD_DATA)))
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $5}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))

# Calculate values
set table RESULTS
splot for [i=1:21:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+2))) t specimen(i)
splot for [i=26:61:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+2))) t specimen(i)
splot for [i=66:156:5] FU_DATA u i:(Ca(i,column(i))):(R(i,column(i),column(i+2))) t specimen(i)
unset table

# Format output file
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.3f,%%.3f\\n\", $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, RESULTS, TMP, TMP, RESULTS))
