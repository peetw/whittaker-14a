#!/usr/bin/env gnuplot

###############################################################################
# SETTINGS
###############################################################################

# Filenames and variables
FU_DATA = "../data/F-vs-U.csv"
PH_DATA = "../data/physical-properties.csv"
CD_DATA = "../data/~Cd-quasi-stiff.csv"

TMP = "tmp.dat"
HEADER = "# F_meas (N),F_pred (N),err (%)"

# CSV input
set datafile separator comma

# Functions for data fitting
RHO = 1000.0

specimen(i) = system(sprintf("awk -F, 'NR == 1 {print $%i}' %s", i, FU_DATA))
params(S) = (CD = Cd(S), AP = Ap(S))
Cd(S) = (substr(S,1,1) eq "A" ? ALNUS_CD_mean : (substr(S,1,1) eq "P" ? POPULUS_CD_mean : SALIX_CD_mean))

F(i,U) = (params(specimen(i)), 0.5 * RHO * CD * AP * U**2)

error(meas,pred) = 100.0 * abs(meas - pred) / meas


###############################################################################
# FOLIATED
###############################################################################

RESULTS = "../data/~classical-pred-fol.csv"

# Species-averaged drag coefficients
stats CD_DATA index 0 u 2 name "ALNUS_CD" nooutput
stats CD_DATA index 1 u 2 name "POPULUS_CD" nooutput
stats CD_DATA index 2 u 2 name "SALIX_CD" nooutput

# Projected area
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $4}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))

# Calculate model error
set table RESULTS
splot for [i=1:21:5] FU_DATA u i+1:(F(i,column(i))):(error(column(i+1),F(i,column(i)))) t specimen(i)
splot for [i=26:61:5] FU_DATA u i+1:(F(i,column(i))):(error(column(i+1),F(i,column(i)))) t specimen(i)
splot for [i=66:156:5] FU_DATA u i+1:(F(i,column(i))):(error(column(i+1),F(i,column(i)))) t specimen(i)
unset table

# Format output file
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.2f,%%.2f,%%.2f\\n\", $1, $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, RESULTS, TMP, TMP, RESULTS))


###############################################################################
# DEFOLIATED
###############################################################################

RESULTS = "../data/~classical-pred-defol.csv"

# Species-averaged drag coefficients
stats CD_DATA index 0 u 3 name "ALNUS_CD" nooutput
stats CD_DATA index 1 u 3 name "POPULUS_CD" nooutput
stats CD_DATA index 2 u 3 name "SALIX_CD" nooutput

# Projected area
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $5}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))

# Calculate model error
set table RESULTS
splot for [i=1:21:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
splot for [i=26:61:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
splot for [i=66:156:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
unset table

# Format output file
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.2f,%%.2f,%%.2f\\n\", $1, $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, RESULTS, TMP, TMP, RESULTS))
