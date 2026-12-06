# ==============================================================================
# Script: scripts/00_run_all.R
# Purpose: Master reproduction pipeline for buan314-370-project-archer.
#          Runs all numbered scripts in order from clean isolated environments,
#          reports elapsed time per step, and lists all generated output files.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

t_start <- Sys.time()
cat("==============================================================================\n")
cat("Starting full reproducible pipeline from clean environments...\n")
cat(sprintf("Start time: %s | R: %s\n", format(t_start, "%Y-%m-%d %H:%M:%S"), R.version.string))
cat("==============================================================================\n\n")

pipeline_scripts <- c(
  "scripts/01_collect_and_provenance.R",
  "scripts/02_audit_raw_data.R",
  "scripts/03_clean_data.R",
  "scripts/04_generate_codebook.R",
  "scripts/04_validate_clean_data.R",
  "scripts/05_eda_tables.R",
  "scripts/06_correlation_matrix.R",
  "scripts/07_eda_charts.R",
  "scripts/08_models.R",
  "scripts/09_export_page_data.R"
)

step_times <- numeric(length(pipeline_scripts))
for (i in seq_along(pipeline_scripts)) {
  sc <- pipeline_scripts[i]
  cat(sprintf("[%d/%d] Running %s ...\n", i, length(pipeline_scripts), sc))
  t0 <- Sys.time()
  source(sc, local = new.env(parent = globalenv()), echo = FALSE)
  dt <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  step_times[i] <- dt
  cat(sprintf("      Finished %s in %.1f seconds.\n\n", sc, dt))
}

total_secs <- as.numeric(difftime(Sys.time(), t_start, units = "secs"))
cat("==============================================================================\n")
cat(sprintf("Pipeline completed successfully in %.1f seconds (%.2f minutes)!\n", total_secs, total_secs / 60))
cat("==============================================================================\n\n")

generated_files <- sort(c(
  list.files("data/processed", full.names = TRUE),
  list.files("output/tables", full.names = TRUE),
  list.files("output/figures", full.names = TRUE),
  "output/palette.json",
  "documentation/data_provenance.md",
  "documentation/data_audit.md",
  "documentation/wrangling_log.md",
  "documentation/codebook.md",
  "documentation/model_results.md"
))
generated_files <- generated_files[file.exists(generated_files)]
cat(sprintf("Generated/verified %d output artifacts:\n", length(generated_files)))
cat(paste0("  - ", generated_files), sep = "\n")
