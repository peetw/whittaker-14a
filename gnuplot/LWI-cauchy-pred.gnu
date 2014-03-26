#!/usr/bin/env gnuplot

###############################################################################
# SETTINGS
###############################################################################

# Filenames and variables
FU_DATA = "../data/LWI-F-vs-U.csv"
PH_DATA = "../data/LWI-physical-properties.csv"
VG_DATA = "../data/~Vogel-exponents.csv"
CD_DATA = "../data/~Cd-quasi-stiff.csv"
RESULTS = "../data/~LWI-cauchy-pred.csv"
RESULTS2 = "../data/~LWI-cauchy-pred2.csv"

TMP = "tmp.dat"
TMP1 = "tmp1.dat"
TMP2 = "tmp2.dat"

# CSV input
set datafile separator comma

# Functions for data fitting
RHO = 1000
f(x) = x
max(x,y) = (x > y ? x : y)

specimen(i) = system(sprintf("awk -F, 'NR == 1 {print $%i}' %s", i, FU_DATA))
params(S) = (CD = POPULUS_CD_mean, AP = Ap(S), H = h(S), W = w(S), EI = ei(S), E = POPULUS_VOGEL_mean)
Ap(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $4}' %s", S, PH_DATA)))
h(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $2}' %s", S, PH_DATA)))
w(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $3}' %s", S, PH_DATA)))
ei(S) = real(system(sprintf("awk -F, '$1 == \"%s\" {print $5}' %s", S, PH_DATA)))

Ca(U) = max(1, (RHO * U**2 * AP * H * W) / EI)

F(i,U) = (params(specimen(i)), 0.5 * RHO * CD * AP * Ca(U)**(E/2) * U**2)

error(meas,pred) = 100 * abs(meas - pred) / meas


###############################################################################
# CAUCHY
###############################################################################

# Species-averaged Vogel exponents
stats VG_DATA index 1 u 4 name "POPULUS_VOGEL" nooutput

# Species-averaged drag coefficients
stats CD_DATA index 1 u 2 name "POPULUS_CD" nooutput

# Calculate model error
set table TMP1
splot for [i=1:4:3] FU_DATA u i+1:(F(i,column(i))):(error(column(i+1),F(i,column(i)))) t specimen(i)
unset table

# Format output file
HEADER = "F_meas (N), F_pred (N), err (%)"
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.3f,%%.3f,%%.2f\\n\", $1, $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, TMP1, TMP, TMP, TMP1))


###############################################################################
# CLASSICAL
###############################################################################

# Classical drag equation
F(i,U) = (params(specimen(i)), 0.5 * RHO * CD * AP * U**2)

# Calculate model error
set table TMP2
splot for [i=1:4:3] FU_DATA u i:(F(i,column(i))):(error(column(i+1),F(i,column(i)))) t specimen(i)
unset table

# Format output file
HEADER = "# U (m/s), F_clas (N), err (%)"
system(sprintf("awk '{prev[NR] = $4; if ($2 == \"Curve\") {name = $4; gsub(/\"/, \"\", name)} else if ($4 == \"i\") {if (prev[NR-1] == \"z\") {if (NR == 7) {print \"# \"name\"\\n%s\"} else {print \"\\n\\n# \"name\"\\n%s\"}} printf(\"%%.3f,%%.3f,%%.2f\\n\", $1, $2, $3)}}' %s >> %s && mv %s %s", HEADER, HEADER, TMP2, TMP, TMP, TMP2))

# Merge Cauchy and classical data
system(sprintf("paste -d, %s %s | sed -e 's/^,$//g' -e 's/[^)],#.*//g' | awk -F, '{if (!NF || /^#/) {print} else {print $4\",\"$1\",\"$2\",\"$3\",\"$5\",\"$6}}' > %s && rm %s %s", TMP1, TMP2, RESULTS, TMP1, TMP2))
