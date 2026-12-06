# ==============================================================================
# Script: scripts/04_generate_codebook.R
# Purpose: Generate `documentation/codebook.md` directly from the cleaned
#          dataset (`data/processed/ca_res_solar_2010_2025_clean.rds`) with
#          exact data types, definitions, missing rates, and summary values.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)

clean_rds  <- "data/processed/ca_res_solar_2010_2025_clean.rds"
codebook   <- "documentation/codebook.md"
prompt_log <- "documentation/prompt_log.md"

if (!file.exists(clean_rds)) {
  stop("Clean dataset not found at: ", clean_rds, ". Run scripts/03_clean_data.R first.")
}

df_clean <- readRDS(clean_rds)
n_rows <- nrow(df_clean)
n_cols <- ncol(df_clean)

# Metadata dictionary mapping exact column names to role, units, and definitions
var_meta <- tribble(
  ~Variable, ~Role, ~Unit_or_Coding, ~Definition_and_Formula,
  "data_provider_1", "Identifier", "Text", "Primary reporting utility or state incentive program administrator (LBNL source).",
  "data_provider", "Identifier", "Text", "Reporting utility or program administrator identifier (LBNL source).",
  "system_ID_1", "Identifier", "Text", "Unique system installation ID assigned by primary data provider (`NA` if unreported).",
  "installation_date", "Time", "YYYY-MM-DD (Text)", "System interconnection or installation completion date.",
  "install_year", "Time / Feature", "Integer (2010–2025)", "Derived 4-digit installation year extracted from `installation_date` (Rule 1A & 8A).",
  "state", "Geography", "Text (`CA`)", "State code filtered strictly to California (`CA`).",
  "city", "Geography", "Title Case Text", "Standardized municipality name (`str_to_title(str_squish(city))`, Rule 6A).",
  "zip_code", "Geography", "5-Digit Text", "5-digit California ZIP code preserved with leading zeros (Rule 7A).",
  "customer_segment", "Cohort", "`RES`, `RES_SF`, `RES_MF`", "Residential customer segment: general residential, single-family, or multi-family.",
  "PV_system_size_DC", "Predictor (X)", "kW DC", "Total DC nameplate capacity of the PV array; filtered to `(0, 100]` kW DC (Rule 5A).",
  "total_installed_price", "Raw Outcome", "USD ($)", "Total pre-incentive installed system price; filtered to `(0, 500,000]` USD (Rule 4A).",
  "rebate_or_grant", "Control", "USD ($)", "Direct cash rebate or grant received (`NA` if unreported or `-1` in raw file).",
  "third_party_owned", "Raw Ownership", "0 / 1 / NA", "LBNL indicator for third-party ownership (lease/PPA = 1, host-owned = 0).",
  "battery_rated_capacity_kW", "Storage Spec", "kW", "Rated continuous power capacity of paired battery storage (`NA` if none/unreported).",
  "battery_rated_capacity_kWh", "Storage Spec", "kWh", "Rated energy storage capacity of paired battery storage (`NA` if none/unreported).",
  "module_efficiency_1", "Tech Control", "Proportion (0–1)", "Nameplate efficiency of primary PV module model (`NA` if unreported).",
  "med_inc_HH_tract", "Socioeconomic", "USD ($)", "Census tract median household income matched by LBNL (`NA` if unreported).",
  "med_inc_HH_county", "Socioeconomic", "USD ($)", "County median household income matched by LBNL (`NA` if unreported).",
  "loan_inferred_confidence", "Financing", "Score (0–1)", "LBNL text-mined confidence score for loan financing (`NA` if unreported).",
  "cash_inferred_confidence", "Financing", "Score (0–1)", "LBNL text-mined confidence score for cash purchase (`NA` if unreported).",
  "price_per_watt", "Primary Outcome (Y)", "$/W DC", "Derived unit installed cost: `total_installed_price / (PV_system_size_DC * 1000)`; bounded `[0.50, 25.00]` (Rule 5A & 8A).",
  "high_cost_bin", "Binary Outcome (Y)", "0 / 1 Integer", "Derived high-cost indicator: `1` if `price_per_watt > 4.50`, `0` otherwise (Rule 8A).",
  "tpo_bin", "Predictor (X)", "0 / 1 Integer", "Derived third-party ownership binary: `1` if `third_party_owned == 1`, `0` if `0`, else `NA` (Rule 8A).",
  "has_battery", "Predictor (X)", "0 / 1 Integer", "Derived storage indicator: `1` if `battery_rated_capacity_kWh > 0` or `kW > 0`, `0` otherwise (Rule 8A).",
  "rel_tract_income", "Predictor (X)", "Ratio", "Derived relative neighborhood income: `med_inc_HH_tract / med_inc_HH_county` (Rule 8A)."
)

# Compute live summary statistics for each column in df_clean
summary_rows <- map_dfr(names(df_clean), function(col_name) {
  x <- df_clean[[col_name]]
  r_type <- class(x)[1]
  miss_pct <- sprintf("%.2f%%", 100 * mean(is.na(x)))
  n_uniq <- n_distinct(x, na.rm = TRUE)
  
  if (is.numeric(x)) {
    x_valid <- x[!is.na(x)]
    if (length(x_valid) == 0) {
      dist_str <- "All NA"
    } else if (all(x_valid %in% c(0, 1))) {
      dist_str <- sprintf("0: %s | 1: %s (Mean: %.3f)",
                          format(sum(x_valid == 0), big.mark = ","),
                          format(sum(x_valid == 1), big.mark = ","),
                          mean(x_valid))
    } else {
      dist_str <- sprintf("Min: %.2f | Med: %.2f | Mean: %.2f | Max: %.2f",
                          min(x_valid), median(x_valid), mean(x_valid), max(x_valid))
    }
  } else {
    top_vals <- sort(table(x, useNA = "no"), decreasing = TRUE)
    top_k <- head(top_vals, 3)
    dist_str <- sprintf("%s distinct; Top: %s",
                        format(n_uniq, big.mark = ","),
                        paste0(names(top_k), " (", format(as.integer(top_k), big.mark = ","), ")", collapse = ", "))
  }
  
  tibble(
    Variable     = col_name,
    R_Type       = r_type,
    Missing_Rate = miss_pct,
    Distribution = dist_str
  )
})

cb_table <- summary_rows |>
  left_join(var_meta, by = "Variable") |>
  mutate(
    Role            = coalesce(Role, "Attribute"),
    Unit_or_Coding  = coalesce(Unit_or_Coding, R_Type),
    Definition_and_Formula = coalesce(Definition_and_Formula, "Cleaned variable retained from LBNL Tracking the Sun dataset.")
  )

# Format Markdown table
md_lines <- c(
  "# Data Codebook — Cleaned California Residential PV Dataset (2010–2025)",
  "",
  sprintf("- **Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("- **Dataset File:** `%s` (and `.csv` mirror)", clean_rds),
  sprintf("- **Dimensions:** `%s` rows x `%d` columns", format(n_rows, big.mark = ","), n_cols),
  "- **Cleaning Rules Applied:** Rules `1A–8A` documented in `documentation/wrangling_log.md`.",
  "",
  "## Variable Dictionary & Empirical Distributions",
  "",
  "| Variable | Role | R Type | Unit / Coding | Missing Rate | Empirical Range / Top Values | Definition & Formula |",
  "| :--- | :--- | :--- | :--- | ---: | :--- | :--- |"
)

for (i in seq_len(nrow(cb_table))) {
  r <- cb_table[i, ]
  md_lines <- c(md_lines, sprintf(
    "| `%s` | %s | `%s` | %s | %s | %s | %s |",
    r$Variable, r$Role, r$R_Type, r$Unit_or_Coding,
    r$Missing_Rate, r$Distribution, r$Definition_and_Formula
  ))
}

writeLines(md_lines, codebook)
message("Generated ", codebook, " covering ", n_cols, " variables.")

# Append execution log to documentation/prompt_log.md
prompt_entry <- c(
  "",
  sprintf("## %s — Part 5.4 Codebook Generation (`scripts/04_generate_codebook.R`)", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
  sprintf("- **Input:** `%s` (`%s` rows x `%d` columns).", clean_rds, format(n_rows, big.mark = ","), n_cols),
  sprintf("- **Output:** `%s` with exact R types, missingness rates, empirical distributions, and derived variable formulas.", codebook)
)
cat(paste(prompt_entry, collapse = "\n"), "\n", file = prompt_log, append = TRUE)
message("Appended audit entry to ", prompt_log)