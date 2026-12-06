# ==============================================================================
# Script: scripts/05_eda_tables.R
# Purpose: Prompt 6.2 - Compute pure numerical summary tables answering Q1-Q12
#          from documentation/eda_plan.md on the cleaned CA residential PV
#          dataset (n = 1,870,496; 2010-2025).
# Constraints: Numbers only; no interpretation and no charts. Show exact counts
#              behind every mean, median, and percentage; flag any group < 30.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)

# 0. Setup directories & load clean dataset ------------------------------------
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

clean_rds  <- "data/processed/ca_res_solar_2010_2025_clean.rds"
prompt_log <- "documentation/prompt_log.md"

df <- readRDS(clean_rds) |>
  mutate(
    # Construct 4 official household income bands specified in problem statement
    income_band = case_when(
      is.na(rel_tract_income)  ~ "Missing Income",
      rel_tract_income < 0.80  ~ "< 80% (Low Income)",
      rel_tract_income <= 1.00 ~ "80% to 100%",
      rel_tract_income <= 1.20 ~ "100% to 120%",
      rel_tract_income > 1.20  ~ "> 120% (High Income)"
    ),
    income_band = factor(
      income_band,
      levels = c("< 80% (Low Income)", "80% to 100%", "100% to 120%", "> 120% (High Income)", "Missing Income")
    ),
    ownership_label = case_when(
      is.na(tpo_bin) ~ "Missing Ownership",
      tpo_bin == 1   ~ "Third-Party Owned (TPO = 1)",
      tpo_bin == 0   ~ "Host-Owned (TPO = 0)"
    ),
    battery_label = ifelse(has_battery == 1, "With Battery (1)", "Solar Only (0)")
  )

# Helper function to flag groups with N < 30 and export/print cleanly
finalize_and_save <- function(tbl, filename, q_label) {
  # Identify primary count column to check < 30 threshold
  count_cols <- intersect(names(tbl), c("Total_Installations_N", "Valid_N", "Group_N"))
  if (length(count_cols) > 0) {
    primary_n <- tbl[[count_cols[1]]]
    tbl <- tbl |>
      mutate(`Small_Group_Flag (<30)` = ifelse(primary_n < 30, "FLAG: N < 30", "OK"))
  }
  out_path <- file.path("output/tables", filename)
  write_csv(tbl, out_path)
  cat("\n====================================================================\n")
  cat(sprintf("%s -> Saved: %s\n", q_label, out_path))
  cat("====================================================================\n")
  print(as.data.frame(tbl), row.names = FALSE)
  invisible(tbl)
}

# ==============================================================================
# Q1: One-variable (Outcome) - Installed Price per Watt ($/W DC) Distribution
# ==============================================================================
q01_tbl <- df |>
  summarise(
    `Total_Installations_N`           = n(),
    `Valid_Price_per_Watt_N`          = sum(!is.na(price_per_watt)),
    `Mean_Price_per_Watt_USD_W`       = round(mean(price_per_watt, na.rm = TRUE), 4),
    `SD_Price_per_Watt_USD_W`         = round(sd(price_per_watt, na.rm = TRUE), 4),
    `Min_Price_per_Watt_USD_W`        = round(min(price_per_watt, na.rm = TRUE), 4),
    `P10_Price_per_Watt_USD_W`        = round(quantile(price_per_watt, 0.10, na.rm = TRUE), 4),
    `P25_Price_per_Watt_USD_W`        = round(quantile(price_per_watt, 0.25, na.rm = TRUE), 4),
    `Median_Price_per_Watt_USD_W`     = round(median(price_per_watt, na.rm = TRUE), 4),
    `P75_Price_per_Watt_USD_W`        = round(quantile(price_per_watt, 0.75, na.rm = TRUE), 4),
    `P90_Price_per_Watt_USD_W`        = round(quantile(price_per_watt, 0.90, na.rm = TRUE), 4),
    `Max_Price_per_Watt_USD_W`        = round(max(price_per_watt, na.rm = TRUE), 4),
    `IQR_Price_per_Watt_USD_W`        = round(IQR(price_per_watt, na.rm = TRUE), 4),
    `High_Cost_Over_4.50_N`           = sum(high_cost_bin == 1, na.rm = TRUE),
    `High_Cost_Over_4.50_Pct`         = round(100 * mean(high_cost_bin, na.rm = TRUE), 2)
  )
finalize_and_save(q01_tbl, "q01_outcome_ppw_distribution.csv", "Q1: Outcome Distribution")

# ==============================================================================
# Q2: One-variable (Drivers) - System Size, Ownership, Battery, Income Group
# ==============================================================================
q02_cont <- bind_rows(
  df |> summarise(
    `Driver_Variable_Label` = "PV System Size (kW DC)",
    `Category_or_Metric`    = "Continuous Distribution",
    `Valid_N`               = sum(!is.na(PV_system_size_DC)),
    `Share_of_Total_Pct`    = round(100 * sum(!is.na(PV_system_size_DC)) / n(), 2),
    `Mean`                  = round(mean(PV_system_size_DC, na.rm = TRUE), 3),
    `SD`                    = round(sd(PV_system_size_DC, na.rm = TRUE), 3),
    `Median`                = round(median(PV_system_size_DC, na.rm = TRUE), 3),
    `IQR`                   = round(IQR(PV_system_size_DC, na.rm = TRUE), 3)
  ),
  df |> summarise(
    `Driver_Variable_Label` = "Relative Tract-to-County Income Ratio",
    `Category_or_Metric`    = "Continuous Distribution",
    `Valid_N`               = sum(!is.na(rel_tract_income)),
    `Share_of_Total_Pct`    = round(100 * sum(!is.na(rel_tract_income)) / n(), 2),
    `Mean`                  = round(mean(rel_tract_income, na.rm = TRUE), 3),
    `SD`                    = round(sd(rel_tract_income, na.rm = TRUE), 3),
    `Median`                = round(median(rel_tract_income, na.rm = TRUE), 3),
    `IQR`                   = round(IQR(rel_tract_income, na.rm = TRUE), 3)
  )
)

q02_cat <- bind_rows(
  df |> count(ownership_label, name = "Valid_N") |>
    mutate(
      `Driver_Variable_Label` = "Third-Party Ownership (tpo_bin)",
      `Category_or_Metric`    = ownership_label,
      `Share_of_Total_Pct`    = round(100 * Valid_N / sum(Valid_N), 2),
      `Mean` = NA_real_, `SD` = NA_real_, `Median` = NA_real_, `IQR` = NA_real_
    ) |> select(-ownership_label),
  df |> count(battery_label, name = "Valid_N") |>
    mutate(
      `Driver_Variable_Label` = "Paired Battery Storage (has_battery)",
      `Category_or_Metric`    = battery_label,
      `Share_of_Total_Pct`    = round(100 * Valid_N / sum(Valid_N), 2),
      `Mean` = NA_real_, `SD` = NA_real_, `Median` = NA_real_, `IQR` = NA_real_
    ) |> select(-battery_label),
  df |> count(income_band, name = "Valid_N") |>
    mutate(
      `Driver_Variable_Label` = "Household Income Group (income_band)",
      `Category_or_Metric`    = as.character(income_band),
      `Share_of_Total_Pct`    = round(100 * Valid_N / sum(Valid_N), 2),
      `Mean` = NA_real_, `SD` = NA_real_, `Median` = NA_real_, `IQR` = NA_real_
    ) |> select(-income_band)
)

q02_tbl <- bind_rows(q02_cont, q02_cat)
finalize_and_save(q02_tbl, "q02_drivers_distributions.csv", "Q2: Main Drivers Distributions")

# ==============================================================================
# Q3: Two-variable (Time) - Annual Trajectory (2010-2025)
# ==============================================================================
q03_tbl <- df |>
  group_by(`Installation_Year` = install_year) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `Valid_TPO_N`                 = sum(!is.na(tpo_bin)),
    `TPO_Owned_N`                 = sum(tpo_bin == 1, na.rm = TRUE),
    `TPO_Share_Valid_Pct`         = round(100 * mean(tpo_bin, na.rm = TRUE), 2),
    `Battery_Paired_N`            = sum(has_battery == 1),
    `Battery_Share_Pct`           = round(100 * mean(has_battery), 2),
    .groups = "drop"
  )
finalize_and_save(q03_tbl, "q03_annual_trends_2010_2025.csv", "Q3: Annual Trajectory (2010-2025)")

# ==============================================================================
# Q4: Two-variable (Numeric x Numeric) - System Capacity Brackets vs Price/Watt
# ==============================================================================
q04_tbl <- df |>
  mutate(
    `System_Size_Bracket_kW_DC` = case_when(
      PV_system_size_DC <= 4  ~ "1. <= 4 kW DC",
      PV_system_size_DC <= 6  ~ "2. > 4 to 6 kW DC",
      PV_system_size_DC <= 8  ~ "3. > 6 to 8 kW DC",
      PV_system_size_DC <= 10 ~ "4. > 8 to 10 kW DC",
      PV_system_size_DC <= 15 ~ "5. > 10 to 15 kW DC",
      PV_system_size_DC > 15  ~ "6. > 15 kW DC"
    )
  ) |>
  group_by(`System_Size_Bracket_kW_DC`) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Share_of_Total_Pct`          = round(100 * n() / nrow(df), 2),
    `Median_Size_kW_DC`           = round(median(PV_system_size_DC), 2),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `High_Cost_Over_4.50_Pct`     = round(100 * mean(high_cost_bin), 2),
    .groups = "drop"
  )
finalize_and_save(q04_tbl, "q04_size_vs_ppw.csv", "Q4: System Size vs Price per Watt")

# ==============================================================================
# Q5: Two-variable (Numeric x Category) - Third-Party Ownership vs Price/Watt
# ==============================================================================
q05_tbl <- df |>
  group_by(`Ownership_Status` = ownership_label) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Share_of_Total_Pct`          = round(100 * n() / nrow(df), 2),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `SD_Price_per_Watt_USD_W`     = round(sd(price_per_watt), 3),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `High_Cost_Over_4.50_N`       = sum(high_cost_bin == 1),
    `High_Cost_Over_4.50_Pct`     = round(100 * mean(high_cost_bin), 2),
    .groups = "drop"
  )
finalize_and_save(q05_tbl, "q05_ownership_vs_ppw.csv", "Q5: Ownership vs Price per Watt")

# ==============================================================================
# Q6: Two-variable (Numeric x Category) - Battery Storage vs Price/Watt
# ==============================================================================
q06_tbl <- df |>
  group_by(`Battery_Storage_Status` = battery_label) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Share_of_Total_Pct`          = round(100 * n() / nrow(df), 2),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `SD_Price_per_Watt_USD_W`     = round(sd(price_per_watt), 3),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `High_Cost_Over_4.50_N`       = sum(high_cost_bin == 1),
    `High_Cost_Over_4.50_Pct`     = round(100 * mean(high_cost_bin), 2),
    .groups = "drop"
  )
finalize_and_save(q06_tbl, "q06_battery_vs_ppw.csv", "Q6: Battery Storage vs Price per Watt")

# ==============================================================================
# Q7: Two-variable (Numeric x Category) - Household Income Group vs Price/Watt
# ==============================================================================
q07_tbl <- df |>
  group_by(`Household_Income_Group` = income_band) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Share_of_Total_Pct`          = round(100 * n() / nrow(df), 2),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `SD_Price_per_Watt_USD_W`     = round(sd(price_per_watt), 3),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `High_Cost_Over_4.50_Pct`     = round(100 * mean(high_cost_bin), 2),
    .groups = "drop"
  )
finalize_and_save(q07_tbl, "q07_income_group_vs_ppw.csv", "Q7: Household Income Group vs Price per Watt")

# ==============================================================================
# Q8: Two-variable (Category x Category) - Income Group x TPO & Battery Shares
# ==============================================================================
q08_tbl <- df |>
  group_by(`Household_Income_Group` = income_band) |>
  summarise(
    `Total_Installations_N` = n(),
    `Share_of_Total_Pct`    = round(100 * n() / nrow(df), 2),
    `Valid_TPO_N`           = sum(!is.na(tpo_bin)),
    `TPO_Owned_N`           = sum(tpo_bin == 1, na.rm = TRUE),
    `TPO_Share_Valid_Pct`   = round(100 * mean(tpo_bin, na.rm = TRUE), 2),
    `Battery_Paired_N`      = sum(has_battery == 1),
    `Battery_Share_Pct`     = round(100 * mean(has_battery), 2),
    .groups = "drop"
  )
finalize_and_save(q08_tbl, "q08_income_group_x_tpo_battery.csv", "Q8: Income Group x TPO & Battery Adoption")

# ==============================================================================
# Q9: Three-variable (Within Groups) - Income Group x Ownership x Price/Watt
# ==============================================================================
q09_tbl <- df |>
  group_by(`Household_Income_Group` = income_band, `Ownership_Status` = ownership_label) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    `High_Cost_Over_4.50_Pct`     = round(100 * mean(high_cost_bin), 2),
    .groups = "drop"
  )
finalize_and_save(q09_tbl, "q09_income_x_ownership_ppw.csv", "Q9: Income Group x Ownership x Price per Watt")

# ==============================================================================
# Q10: Three-variable (Within Groups) - Battery x Capacity Tier x Policy Era
# ==============================================================================
q10_tbl <- df |>
  mutate(
    `Policy_Era`    = ifelse(install_year <= 2022, "Pre-NEM 3.0 (2010-2022)", "Post-NEM 3.0 (2023-2025)"),
    `Capacity_Tier` = ifelse(PV_system_size_DC <= 6, "Small (<= 6 kW DC)", "Large (> 6 kW DC)")
  ) |>
  group_by(`Policy_Era`, `Capacity_Tier`, `Battery_Storage_Status` = battery_label) |>
  summarise(
    `Total_Installations_N`       = n(),
    `Median_Price_per_Watt_USD_W` = round(median(price_per_watt), 3),
    `Mean_Price_per_Watt_USD_W`   = round(mean(price_per_watt), 3),
    `IQR_Price_per_Watt_USD_W`    = round(IQR(price_per_watt), 3),
    .groups = "drop"
  )
finalize_and_save(q10_tbl, "q10_battery_x_size_era_ppw.csv", "Q10: Battery x Size Tier x Policy Era")

# ==============================================================================
# Q11: Three-variable (Time x Income Reach) - Low (<80%) vs High (>120%) Over Time
# ==============================================================================
q11_tbl <- df |>
  filter(income_band %in% c("< 80% (Low Income)", "> 120% (High Income)")) |>
  left_join(df |> count(install_year, name = "Annual_All_CA_N"), by = "install_year") |>
  group_by(`Installation_Year` = install_year, `Household_Income_Group` = income_band) |>
  summarise(
    `Total_Installations_N`   = n(),
    `Annual_All_CA_N`         = first(Annual_All_CA_N),
    `Share_of_Annual_CA_Pct`  = round(100 * n() / first(Annual_All_CA_N), 2),
    `Valid_TPO_N`             = sum(!is.na(tpo_bin)),
    `TPO_Share_Valid_Pct`     = round(100 * mean(tpo_bin, na.rm = TRUE), 2),
    `Battery_Paired_N`        = sum(has_battery == 1),
    `Battery_Share_Pct`       = round(100 * mean(has_battery), 2),
    `Median_Price_per_Watt`   = round(median(price_per_watt), 3),
    .groups = "drop"
  )
finalize_and_save(q11_tbl, "q11_low_vs_high_income_over_time.csv", "Q11: Low vs High Income Over Time")

# ==============================================================================
# Q12: Missing & Unusual Values - Missingness by Year & Sensitivity Check
# ==============================================================================
q12_yearly_miss <- df |>
  group_by(`Installation_Year` = install_year) |>
  summarise(
    `Total_Installations_N`    = n(),
    `Missing_TPO_N`            = sum(is.na(tpo_bin)),
    `Missing_TPO_Pct`          = round(100 * mean(is.na(tpo_bin)), 2),
    `Missing_Income_N`         = sum(is.na(rel_tract_income)),
    `Missing_Income_Pct`       = round(100 * mean(is.na(rel_tract_income)), 2),
    `Missing_Rebate_N`         = sum(is.na(rebate_or_grant)),
    `Missing_Rebate_Pct`       = round(100 * mean(is.na(rebate_or_grant)), 2),
    `Full_Sample_Median_PPW`   = round(median(price_per_watt), 3),
    `Complete_Case_N`          = sum(!is.na(tpo_bin) & !is.na(rel_tract_income)),
    `Complete_Case_Median_PPW` = round(median(price_per_watt[!is.na(tpo_bin) & !is.na(rel_tract_income)]), 3),
    .groups = "drop"
  )
finalize_and_save(q12_yearly_miss, "q12_missingness_sensitivity.csv", "Q12: Missingness & Sensitivity by Year")

# ==============================================================================
# Append Execution Log to documentation/prompt_log.md
# ==============================================================================
prompt_entry <- c(
  "",
  sprintf("## %s — Part 6.2 Exploratory Numerical Tables (`scripts/05_eda_tables.R`)", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
  "- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows).",
  "- **Output:** 12 numerical summary tables (`q01_outcome_ppw_distribution.csv` through `q12_missingness_sensitivity.csv`) saved in `output/tables/` with exact cell counts and `< 30` small-group flags."
)
cat(paste(prompt_entry, collapse = "\n"), "\n", file = prompt_log, append = TRUE)
cat("\nCompleted Prompt 6.2: All 12 pure numerical tables saved to output/tables/.\n")