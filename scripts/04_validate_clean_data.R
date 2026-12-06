# ==============================================================================
# Script: scripts/04_validate_clean_data.R
# Purpose: Prompt 5.5 - Automated assertions verifying processed dataset integrity
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)

clean_rds <- "data/processed/ca_res_solar_2010_2025_clean.rds"
stopifnot(file.exists(clean_rds))

df <- readRDS(clean_rds)
cat("Running Prompt 5.5 Automated Validation Checks...\n")

# 1. Row count check
stopifnot(nrow(df) == 1870496L)
cat("[PASS 1/10] Row count verified: 1,870,496 rows.\n")

# 2. Zero 100%-missing columns
stopifnot(all(colMeans(is.na(df)) < 1.0))
cat("[PASS 2/10] Zero 100%-missing columns remain.\n")

# 3. Study window (2010-2025) & Date type
stopifnot(inherits(df$installation_date, "Date"))
stopifnot(all(df$install_year >= 2010L & df$install_year <= 2025L, na.rm = FALSE))
cat("[PASS 3/10] installation_date is Date type; install_year within 2010-2025.\n")

# 4. System size & price per watt bounds (Rule 5A)
stopifnot(all(df$PV_system_size_DC > 0 & df$PV_system_size_DC <= 100, na.rm = FALSE))
stopifnot(all(df$price_per_watt >= 0.50 & df$price_per_watt <= 25.00, na.rm = FALSE))
cat("[PASS 4/10] PV_system_size_DC in (0, 100] and price_per_watt in [$0.50, $25.00].\n")

# 5. High-cost threshold alignment (> $4.50/W)
stopifnot(identical(as.integer(df$high_cost_bin), as.integer(df$price_per_watt > 4.50)))
cat("[PASS 5/10] high_cost_bin matches price_per_watt > 4.50.\n")

# 6. ZIP code format (clean 5-digit text, zero '.0' artifacts)
valid_zips <- df$zip_code[!is.na(df$zip_code)]
stopifnot(!any(grepl("\\.", valid_zips)))
stopifnot(all(grepl("^[0-9]{5}$", valid_zips)))
cat("[PASS 6/10] All non-missing zip_code values are clean 5-digit strings.\n")

# 7. Battery capacity cap (<= 100 kWh)
valid_kwh <- df$battery_rated_capacity_kWh[!is.na(df$battery_rated_capacity_kWh)]
stopifnot(all(valid_kwh > 0 & valid_kwh <= 100))
cat(sprintf("[PASS 7/10] battery_rated_capacity_kWh capped cleanly (max = %.2f kWh).\n", max(valid_kwh)))

# 8. Income unit scale check ($1,000 USD; median tract income around $110k)
med_inc <- median(df$med_inc_HH_tract, na.rm = TRUE)
stopifnot(med_inc >= 50 & med_inc <= 300)
cat(sprintf("[PASS 8/10] Income scale verified in $1,000 USD (median = $%.0fk).\n", med_inc))

# 9. Identifier uniqueness (composite key: data provider + system ID)
id_key <- paste(df$data_provider_1, df$system_ID_1, sep = "|")
n_dup_ids <- sum(duplicated(id_key[!is.na(df$system_ID_1)]))
cat(sprintf("Composite identifier duplicates found: %d\n", n_dup_ids))
stopifnot(n_dup_ids == 0L)
cat("[PASS 9/10] Composite identifier (data_provider_1 + system_ID_1) is unique.\n")

# 10. Categorical allowed values
stopifnot(all(df$tpo_bin %in% c(0L, 1L, NA_integer_)))
stopifnot(all(df$has_battery %in% c(0L, 1L)))
stopifnot(all(df$high_cost_bin %in% c(0L, 1L)))
cat("[PASS 10/10] Categorical variables hold only allowed values.\n")

# Record the run in the wrangling log
log_line <- sprintf("- %s: Prompt 5.5 validation passed 10/10 checks on %s rows (04_validate_clean_data.R).",
                    format(Sys.Date(), "%Y-%m-%d"), format(nrow(df), big.mark = ","))
cat(log_line, "\n", file = "documentation/wrangling_log.md", append = TRUE)