#!/usr/bin/env gnuplot

###############################################################################
# SETTINGS
###############################################################################

# Set filenames and variables
DATA = "input/F-vs-U.csv"
RESULTS = "Vogel_exponents.csv"
NULL = "NULL"

# CSV input
set datafile separator comma

# Create results file
set macro
!echo "#,Foliated,,,,Defoliated" > @RESULTS
!echo "#Specimen,Umin,Umax,b,Rsq,Umin,Umax,b,Rsq" >> @RESULTS

# Functions for data fitting
f(x) = K * x**(2+b)
g(x) = mean

# Loop through all F-vs-U data to perform linear regression
do for [i=1:156:5] {

	# Get specimen name
	SPECIMEN = system(sprintf("awk -F, 'NR==1 {print $%i; exit}' %s", i, DATA))

	###########################################################################
	# FOLIATED
	###########################################################################

	# Ignore data sets with no valid points
	if (SPECIMEN eq "P1") {
		# Update flag
		FOL_DATA = 0
	} else {
		# Get minimum and maximum velocities
		stats DATA u i:(column(i+1)) nooutput
		Umin_fol = STATS_pos_min_y
		Umax_fol = STATS_pos_max_y

		# Fit power-law function to data
		K = 100
		b = -0.75
		fit f(x) DATA u i:(column(i+1)) via K, b

		# Retrieve parameters and residual sum of squares
		K_fol = K
		b_fol = b
		SSR = FIT_WSSR

		# Determine total sum of squares
		mean = 10
		fit g(x) DATA u i:(column(i+1)) via mean
		SST = FIT_WSSR

		# Calculate R2
		RSQ_fol = 1 - SSR/SST

		# Update flag
		FOL_DATA = 1
	}


	###########################################################################
	# DEFOLIATED
	###########################################################################

	# Ignore data sets with no valid points
	if (SPECIMEN eq "A2" || \
		SPECIMEN eq "P2" || SPECIMEN eq "P4" || \
		SPECIMEN eq "S5" || SPECIMEN eq "S6" || SPECIMEN eq "S7") {
		# Update flag
		DEFOL_DATA = 0
	} else {
		# Get minimum and maximum velocities
		stats DATA u i:(column(i+2)) nooutput
		Umin_defol = STATS_pos_min_y
		Umax_defol = STATS_pos_max_y

		# Fit power-law function to data
		K = 100
		b = -0.75
		fit f(x) DATA u i:(column(i+2)) via K, b

		# Retrieve parameters and residual sum of squares
		K_defol = K
		b_defol = b
		SSR = FIT_WSSR

		# Determine total sum of squares
		mean = 10
		fit g(x) DATA u i:(column(i+2)) via mean
		SST = FIT_WSSR

		# Calculate R2
		RSQ_defol = 1 - SSR/SST

		# Update flag
		DEFOL_DATA = 1
	}


	###########################################################################
	# OUTPUT
	###########################################################################

	# Add spacing between species
	if (SPECIMEN eq "P1" || SPECIMEN eq "S1") {
		system(sprintf('echo "\n" >> %s', RESULTS))
	}

	# Output results to file
	if (FOL_DATA == 1 && DEFOL_DATA == 1) {
		system(sprintf('echo "%s,%.3f,%.3f,%.4f,%.4f,%.3f,%.3f,%.4f,%.4f" >> %s', SPECIMEN, Umin_fol, Umax_fol, b_fol, RSQ_fol, Umin_defol, Umax_defol, b_defol, RSQ_defol, RESULTS))
	} else {
		if (FOL_DATA == 1 && DEFOL_DATA == 0) {
			system(sprintf('echo "%s,%.3f,%.3f,%.4f,%.4f,%s,%s,%s,%s" >> %s', SPECIMEN, Umin_fol, Umax_fol, b_fol, RSQ_fol, NULL, NULL, NULL, NULL, RESULTS))
		} else {
			if (FOL_DATA == 0 && DEFOL_DATA == 1) {
				system(sprintf('echo "%s,%s,%s,%s,%s,%.3f,%.3f,%.4f,%.4f" >> %s', SPECIMEN, NULL, NULL, NULL, NULL, Umin_defol, Umax_defol, b_defol, RSQ_defol, RESULTS))
			} else {
				system(sprintf('echo "%s,%s,%s,%s,%s,%s,%s,%s,%s" >> %s', SPECIMEN, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, RESULTS))
			}
		}
	}
}

# Remove fitting log
!rm fit.log
