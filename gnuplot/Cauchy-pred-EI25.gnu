#!/usr/bin/env gnuplot

###############################################################################
# SETTINGS
###############################################################################

# Filenames and variables
FU_DATA = "../data/F-vs-U.csv"
PH_DATA = "../data/Physical_properties.csv"
AP_DATA = "../data/Projected_area.csv"
WD_DATA = "../data/Widths.csv"
VG_DATA = "../data/~Vogel-exponents.csv"
CD_DATA = "../data/~Cd-quasi-stiff.csv"

TMP = "tmp.dat"
HEADER = "# F_meas (N),F_pred (N),err (%)"

# CSV input
set datafile separator comma

# Functions for data fitting
RHO = 1000
f(x) = x
max(x,y) = (x > y ? x : y)

specimen(i) = system(sprintf("awk -F, 'NR == 1 {print $%i}' %s", i, FU_DATA))
params(S) = (CD = Cd(S), AP = Ap(S), H = h(S), W = w(S), EI_25 = ei(S), E = vogel(S))
h(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $2}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))
w(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {if ($2 == \"NULL\") {print \"NaN\"} else {print ($2+$3+$8+$9)/4}}' %s", S, WD_DATA)))
ei(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $22}' %s | sed 's/NULL/NaN/'", S, PH_DATA)))
Cd(S) = (substr(S,1,1) eq "A" ? ALNUS_CD_mean : (substr(S,1,1) eq "P" ? POPULUS_CD_mean : SALIX_CD_mean))
vogel(S) = (substr(S,1,1) eq "A" ? ALNUS_VOGEL_mean : (substr(S,1,1) eq "P" ? POPULUS_VOGEL_mean : SALIX_VOGEL_mean))

Ca(U) = max(1, (RHO * U**2 * AP * H * W) / EI_25)

F(i,U) = (params(specimen(i)), 0.5 * RHO * CD * AP * Ca(U)**(E/2) * U**2)

error(meas,pred) = 100 * abs(meas - pred) / meas


###############################################################################
# FOLIATED
###############################################################################

RESULTS = "../data/~Cauchy-pred-EI25-fol.csv"

# Species-averaged Vogel exponents
stats VG_DATA index 0 u 4 name "ALNUS_VOGEL" nooutput
stats VG_DATA index 1 u 4 name "POPULUS_VOGEL" nooutput
stats VG_DATA index 2 u 4 name "SALIX_VOGEL" nooutput

# Species-averaged drag coefficients
stats CD_DATA index 0 u 2 name "ALNUS_CD" nooutput
stats CD_DATA index 1 u 2 name "POPULUS_CD" nooutput
stats CD_DATA index 2 u 2 name "SALIX_CD" nooutput

# Projected area
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $2}' %s | sed 's/NULL/NaN/'", S, AP_DATA)))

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

RESULTS = "../data/~Cauchy-pred-EI25-defol.csv"

# Species-averaged Vogel exponents
stats VG_DATA index 0 u 8 name "ALNUS_VOGEL" nooutput
stats VG_DATA index 1 u 8 name "POPULUS_VOGEL" nooutput
stats VG_DATA index 2 u 8 name "SALIX_VOGEL" nooutput

# Species-averaged drag coefficients
stats CD_DATA index 0 u 3 name "ALNUS_CD" nooutput
stats CD_DATA index 1 u 3 name "POPULUS_CD" nooutput
stats CD_DATA index 2 u 3 name "SALIX_CD" nooutput

# Projected area
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $8}' %s | sed 's/NULL/NaN/'", S, AP_DATA)))

# Calculate model error
set table RESULTS
splot for [i=1:21:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
splot for [i=26:61:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
splot for [i=66:156:5] FU_DATA u i+2:(F(i,column(i))):(error(column(i+2),F(i,column(i)))) t specimen(i)
unset table

# Format output file
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.2f,%%.2f,%%.2f\\n\", $1, $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, RESULTS, TMP, TMP, RESULTS))
