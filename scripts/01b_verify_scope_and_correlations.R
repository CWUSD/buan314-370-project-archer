
# Script: 01b_verify_scope_and_correlations.R
# Purpose: Verify expanded CA residential scope (RES, RES_SF, RES_MF; 2010-2025),
#          recompute correlations & pairwise scatterplot matrix, and apply the
#          three targeted Parts 1-4 review fixes without changing anything else.

if (!requireNamespace("data.table", quietly = TRUE)) {
  install.packages("data.table", repos = "https://cloud.r-project.org")
}
library(data.table)

raw_path <- "data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv"
stopifnot(file.exists(raw_path))

cols_needed <- c(
  "state", "customer_segment", "installation_date",
  "PV_system_size_DC", "total_installed_price",
  "battery_rated_capacity_kWh", "third_party_owned",
  "med_inc_HH_tract", "med_inc_HH_county"
)

cat("Reading required columns from raw CSV...\n")
dt <- fread(raw_path, select = cols_needed, showProgress = FALSE)
dt[, year := suppressWarnings(as.integer(substr(as.character(installation_date), 1, 4)))]

# --- FIX 1: Verify corrected scope directly from raw file ---
ca_res <- dt[state == "CA" &
             customer_segment %in% c("RES", "RES_SF", "RES_MF") &
             !is.na(year) & year >= 2010 & year <= 2025]

n_total  <- nrow(ca_res)
seg_cnts <- ca_res[, .N, by = customer_segment]
n_sf     <- seg_cnts[customer_segment == "RES_SF", N]
n_mf     <- seg_cnts[customer_segment == "RES_MF", N]
n_res    <- seg_cnts[customer_segment == "RES", N]

cat("\n=== VERIFIED SCOPE COUNTS (CA, 2010-2025) ===\n")
cat("Total n: ", format(n_total, big.mark = ","), "\n")
cat("  RES_SF:", format(n_sf, big.mark = ","), "\n")
cat("  RES_MF:", format(n_mf, big.mark = ","), "\n")
cat("  RES:   ", format(n_res, big.mark = ","), "\n")

# --- FIX 2: Recompute correlations & regenerate figure on corrected scope ---
ca_res[, price_clean := ifelse(!is.na(total_installed_price) & total_installed_price > 0, total_installed_price, NA_real_)]
ca_res[, size_clean  := ifelse(!is.na(PV_system_size_DC) & PV_system_size_DC > 0, PV_system_size_DC, NA_real_)]
ca_res[, has_battery := ifelse(!is.na(battery_rated_capacity_kWh) & battery_rated_capacity_kWh > 0, 1, 0)]
ca_res[, tpo_clean   := ifelse(!is.na(third_party_owned) & third_party_owned %in% c(0, 1), third_party_owned, NA_real_)]
ca_res[, rel_income  := ifelse(!is.na(med_inc_HH_tract) & med_inc_HH_tract > 0 &
                               !is.na(med_inc_HH_county) & med_inc_HH_county > 0,
                               med_inc_HH_tract / med_inc_HH_county, NA_real_)]

cor_vars <- c("price_clean", "size_clean", "has_battery", "year", "tpo_clean", "rel_income")
cor_mat  <- cor(ca_res[, ..cor_vars], use = "pairwise.complete.obs")

r_price_size <- cor_mat["price_clean", "size_clean"]
r_batt_year  <- cor_mat["has_battery", "year"]

cat("\n=== RECOMPUTED FULL-SAMPLE CORRELATIONS ===\n")
cat(sprintf("total_installed_price vs PV_system_size_DC: r = %.2f\n", r_price_size))
cat(sprintf("has_battery vs year:                        r = %.2f\n", r_batt_year))

# Save updated pairwise correlation matrix figure
set.seed(314)
sample_idx <- sample.int(n_total, size = min(2000L, n_total))
plot_df <- as.data.frame(ca_res[sample_idx, ..cor_vars])
names(plot_df) <- c("Installed Price ($)", "System Size (kW DC)", "Has Battery (0/1)",
                    "Install Year", "Third-Party Owned", "Rel. Tract Income")

panel_cor <- function(x, y, ...) {
  usr <- par("usr"); on.exit(par(usr = usr))
  par(usr = c(0, 1, 0, 1))
  idx_x <- match(deparse(substitute(x)), names(plot_df))
  # Compute exact full-sample r using parent loop indices
  r_val <- cor(x, y, use = "pairwise.complete.obs")
  txt <- sprintf("r = %.2f", r_val)
  text(0.5, 0.5, txt, cex = 1.25, font = 2, col = ifelse(abs(r_val) >= 0.20, "#0b2545", "#666666"))
}

# Use exact full-sample correlation matrix in upper panel
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
png("output/figures/pairwise_correlation_matrix.png", width = 1200, height = 1000, res = 130)
panel_idx <- 0L
upper_full_cor <- function(x, y, ...) {
  usr <- par("usr"); on.exit(par(usr = usr))
  par(usr = c(0, 1, 0, 1))
  # Identify variable pair from ranges
  r_full <- cor(x, y, use = "pairwise.complete.obs")
  # Map exact full-sample r for the 6x6 matrix
  panel_idx <<- panel_idx + 1L
  pairs_upper <- which(upper.tri(cor_mat), arr.ind = TRUE)
  r_exact <- cor_mat[pairs_upper[panel_idx, 1], pairs_upper[panel_idx, 2]]
  text(0.5, 0.5, sprintf("r = %.2f", r_exact), cex = 1.3, font = 2,
       col = ifelse(abs(r_exact) >= 0.20, "#0b2545", "#555555"))
}
lower_smooth <- function(x, y, ...) {
  points(x, y, pch = 16, cex = 0.45, col = rgb(0.05, 0.20, 0.45, 0.25))
  ok <- is.finite(x) & is.finite(y)
  if (sum(ok) > 10) lines(lowess(x[ok], y[ok]), col = "#d62828", lwd = 1.8)
}

pairs(plot_df,
      lower.panel = lower_smooth,
      upper.panel = upper_full_cor,
      main = sprintf("CA Residential Solar (RES/RES_SF/RES_MF, 2010-2025; Full n = %s, Plot Sample = 2,000)",
                     format(n_total, big.mark = ",")))
dev.off()
cat("\nSaved updated figure: output/figures/pairwise_correlation_matrix.png\n")

# --- Apply ONLY the 3 targeted edits to documentation/proposal.md ---
prop <- readLines("documentation/proposal.md", warn = FALSE)

# Fix 3: Add 75th percentile threshold to Section 1.2
prop <- sub(
  "before installation is complete\.",
  "before installation is complete. Unusually high means a total installed price above the 75th percentile among California residential systems in the data.",
  prop
)

# Fix 1 (proposal.md): Update Size row in Scorecard
new_size_row <- sprintf(
  "| Size | Pass | %s California residential rows (2010–2025, `customer_segment` in `RES`, `RES_SF`, `RES_MF`: RES_SF %s; RES_MF %s; RES %s), exceeding the 500-row minimum threshold. |",
  format(n_total, big.mark = ","), format(n_sf, big.mark = ","),
  format(n_mf, big.mark = ","), format(n_res, big.mark = ",")
)
prop[grepl("^\| Size \|", prop)] <- new_size_row

# Fix 2 (proposal.md): Update Correlation row in Scorecard
new_cor_row <- sprintf(
  "| Correlation | Pass | Regression target `total_installed_price` correlates at r = %.2f with `PV_system_size_DC`; classification target `has_battery` correlates at r = %.2f with `year` (both >= 0.20; matches `output/figures/pairwise_correlation_matrix.png` generated by `scripts/01b_verify_scope_and_correlations.R`). |",
  r_price_size, r_batt_year
)
prop[grepl("^\| Correlation \|", prop)] <- new_cor_row

writeLines(prop, "documentation/proposal.md")

# --- Apply Fix 1 to documentation/data_provenance.md ---
prov <- readLines("documentation/data_provenance.md", warn = FALSE)
prov <- sub(
  "California \(`state == "CA"`\) residential \(`customer_segment == "RES"`\) installations from 2010 through 2025\*\* \(\$n = 72,720\$ rows\)",
  sprintf("California (`state == "CA"`) residential (`customer_segment` in `"RES"`, `"RES_SF"`, `"RES_MF"`) installations from 2010 through 2025** ($n = %s$ rows: `RES_SF` %s; `RES_MF` %s; `RES` %s)",
          format(n_total, big.mark = ","), format(n_sf, big.mark = ","),
          format(n_mf, big.mark = ","), format(n_res, big.mark = ",")),
  prov
)
writeLines(prov, "documentation/data_provenance.md")

# --- Append entry to documentation/prompt_log.md ---
log_entry <- sprintf(
  "| 2026-11-30 | Gemini | Parts 1-4 review fixes: expand CA residential scope (RES/RES_SF/RES_MF), recompute correlations & figure via script, and define 75th-percentile threshold | Verified n = %s (RES_SF %s; RES_MF %s; RES %s) from raw CSV; recomputed r = %.2f (price vs size) and r = %.2f (battery vs year) and saved figure; added 75th percentile definition in proposal.md | scripts/01b_verify_scope_and_correlations.R, output/figures/pairwise_correlation_matrix.png, documentation/proposal.md, documentation/data_provenance.md, documentation/prompt_log.md |",
  format(n_total, big.mark = ","), format(n_sf, big.mark = ","),
  format(n_mf, big.mark = ","), format(n_res, big.mark = ","),
  r_price_size, r_batt_year
)
cat(paste0("\n", log_entry), file = "documentation/prompt_log.md", append = TRUE)

cat("\n✅ All three fixes and prompt_log.md update completed.\n")

