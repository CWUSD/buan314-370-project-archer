# ==============================================================================
# Script: scripts/00_run_all.R
# Purpose: Master reproduction pipeline for buan314-370-project-archer.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

cat("Starting reproducible pipeline...\n\n")

source("scripts/01_collect_and_provenance.R", echo = FALSE)
source("scripts/02_audit_raw_data.R",         echo = FALSE)
source("scripts/03_clean_data.R",             echo = FALSE)
source("scripts/04_generate_codebook.R",      echo = FALSE)
source("scripts/04_validate_clean_data.R",    echo = FALSE)
source("scripts/05_eda_tables.R",             echo = FALSE)
source("scripts/06_correlation_matrix.R",     echo = FALSE)
source("scripts/07_eda_charts.R",             echo = FALSE)
source("scripts/08_models.R",                 echo = FALSE)

cat("\nPipeline completed successfully!\n")