# ==============================================================================
# Script: scripts/03_clean_data.R
# Purpose: Execute approved data cleaning rules (1A–8A) on LBNL Tracking the Sun
#          California residential PV records (2010–2025), save clean dataset,
#          and auto-generate documentation/wrangling_log.md & prompt_log.md.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)

# 0. Ensure output directories exist -------------------------------------------
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("documentation",  showWarnings = FALSE, recursive = TRUE)

raw_path   <- "data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv"
clean_rds  <- "data/processed/ca_res_solar_2010_2025_clean.rds"
clean_csv  <- "data/processed/ca_res_solar_2010_2025_clean.csv"
log_path   <- "documentation/wrangling_log.md"
prompt_log <- "documentation/prompt_log.md"

# 1. Load raw data (reuse in-memory df_raw if already loaded) ------------------
if (!exists("df_raw")) {
  message("Reading raw CSV from disk...")
  df_raw <- read_csv(
    raw_path,
    col_types = cols(.default = col_character()),
    show_col_types = FALSE
  )
} else {
  message("Reusing existing in-memory `df_raw`...")
}

n_raw_us <- nrow(df_raw)
message(sprintf("Step 0 - Raw US total rows parsed: %s", format(n_raw_us, big.mark = ",")))

# Track exact row counts across every approved step
step_log <- tibble(
  Step         = character(),
  Rule         = character(),
  Description  = character(),
  Rows_Before  = integer(),
  Rows_Dropped = integer(),
  Rows_After   = integer()
)

add_log <- function(df_log, step, rule, desc, n_before, n_after) {
  bind_rows(df_log, tibble(
    Step         = step,
    Rule         = rule,
    Description  = desc,
    Rows_Before  = as.integer(n_before),
    Rows_Dropped = as.integer(n_before - n_after),
    Rows_After   = as.integer(n_after)
  ))
}

# ==============================================================================
# Rule 1A: Scope & Time Period Filtering (CA Residential, 2010–2025)
# ==============================================================================
df_ca <- df_raw |>
  mutate(
    state            = str_squish(toupper(as.character(state))),
    customer_segment = str_squish(toupper(as.character(customer_segment))),
    install_year     = suppressWarnings(as.integer(substr(str_squish(as.character(installation_date)), 1, 4)))
  ) |>
  filter(state == "CA")

n_ca <- nrow(df_ca)
step_log <- add_log(step_log, "1.1", "Rule 1A", "Filter to California (`state == 'CA'`)", n_raw_us, n_ca)

df_ca_res <- df_ca |>
  filter(customer_segment %in% c("RES", "RES_SF", "RES_MF"))

n_ca_res <- nrow(df_ca_res)
step_log <- add_log(step_log, "1.2", "Rule 1A", "Filter to residential segments (`RES`, `RES_SF`, `RES_MF`)", n_ca, n_ca_res)

df_step1 <- df_ca_res |>
  filter(!is.na(install_year), install_year >= 2010, install_year <= 2025)

n_step1 <- nrow(df_step1)
step_log <- add_log(step_log, "1.3", "Rule 1A", "Restrict to study period (`install_year` 2010–2025; drop pre-2010 legacy)", n_ca_res, n_step1)

rm(df_ca, df_ca_res); gc()

# ==============================================================================
# Rule 7A (Part 1 - Column Pruning) & Rule 2A: Select Core Analytical Columns
# & Recode LBNL Sentinel `-1` / `"-1"` to Standard `NA`
# ==============================================================================
core_cols <- c(
  "data_provider_1",
  "data_provider",
  "system_ID_1",
  "installation_date",
  "install_year",
  "state",
  "city",
  "zip_code",
  "customer_segment",
  "PV_system_size_DC",
  "total_installed_price",
  "rebate_or_grant",
  "third_party_owned",
  "battery_rated_capacity_kW",
  "battery_rated_capacity_kWh",
  "module_efficiency_1",
  "med_inc_HH_tract",
  "med_inc_HH_county",
  "loan_inferred_confidence",
  "cash_inferred_confidence"
)

core_cols <- intersect(core_cols, names(df_step1))

numeric_cols <- c(
  "PV_system_size_DC",
  "total_installed_price",
  "rebate_or_grant",
  "third_party_owned",
  "battery_rated_capacity_kW",
  "battery_rated_capacity_kWh",
  "module_efficiency_1",
  "med_inc_HH_tract",
  "med_inc_HH_county",
  "loan_inferred_confidence",
  "cash_inferred_confidence"
)
numeric_cols <- intersect(numeric_cols, core_cols)

df_step2 <- df_step1 |>
  select(all_of(core_cols)) |>
  mutate(
    across(where(is.character), ~ {
      x <- str_squish(.x)
      ifelse(x %in% c("-1", "-1.0", "", "NA", "N/A", "null", "NULL"), NA_character_, x)
    }),
    across(all_of(numeric_cols), ~ {
      val <- suppressWarnings(as.numeric(.x))
      ifelse(!is.na(val) & val == -1, NA_real_, val)
    })
  )

n_step2 <- nrow(df_step2)
step_log <- add_log(step_log, "2", "Rule 2A & 7A", "Prune 17+ hardware model/brand columns & recode sentinel `-1` to `NA`", n_step1, n_step2)

# ==============================================================================
# Rule 3A: Identifier Uniqueness Check (`system_ID_1`)
# ==============================================================================
id_keys <- intersect(c("data_provider_1", "data_provider", "system_ID_1"), names(df_step2))

df_non_na_id <- df_step2 |>
  filter(!is.na(system_ID_1)) |>
  distinct(across(all_of(id_keys)), .keep_all = TRUE)

df_na_id <- df_step2 |>
  filter(is.na(system_ID_1))

df_step3 <- bind_rows(df_non_na_id, df_na_id)
n_step3 <- nrow(df_step3)
step_log <- add_log(step_log, "3", "Rule 3A", "Deduplicate non-missing `data_provider_1 + system_ID_1` (preserve `NA` ID rows)", n_step2, n_step3)

rm(df_non_na_id, df_na_id); gc()

# ==============================================================================
# Rule 4A: Missing or Implausible `total_installed_price` & `PV_system_size_DC`
# ==============================================================================
df_step4 <- df_step3 |>
  mutate(
    total_installed_price = ifelse(
      !is.na(total_installed_price) & (total_installed_price <= 0 | total_installed_price > 500000),
      NA_real_,
      total_installed_price
    ),
    PV_system_size_DC = ifelse(
      !is.na(PV_system_size_DC) & PV_system_size_DC <= 0,
      NA_real_,
      PV_system_size_DC
    )
  ) |>
  filter(!is.na(total_installed_price), !is.na(PV_system_size_DC))

n_step4 <- nrow(df_step4)
step_log <- add_log(step_log, "4", "Rule 4A", "Drop missing or implausible price (`<= 0` or `> $500k`) & missing size", n_step3, n_step4)

# ==============================================================================
# Rule 5A: Residential Size (`<= 100 kW`) & Implied Price-per-Watt (`$0.50–$25/W`)
# ==============================================================================
diag_pre5 <- df_step4 |>
  mutate(ppw_check = total_installed_price / (PV_system_size_DC * 1000)) |>
  summarise(
    base_n      = n(),
    over_100kw  = sum(PV_system_size_DC > 100),
    under_050   = sum(ppw_check < 0.50),
    over_2500   = sum(ppw_check > 25.00),
    keep_pct    = sprintf("%.2f%%", 100 * mean(PV_system_size_DC <= 100 & ppw_check >= 0.50 & ppw_check <= 25.00))
  )

df_step5 <- df_step4 |>
  mutate(price_per_watt = total_installed_price / (PV_system_size_DC * 1000)) |>
  filter(
    PV_system_size_DC > 0,
    PV_system_size_DC <= 100,
    price_per_watt >= 0.50,
    price_per_watt <= 25.00
  )

n_step5 <- nrow(df_step5)
step_log <- add_log(step_log, "5", "Rule 5A", "Enforce `0 < PV_system_size_DC <= 100` kW & `0.50 <= price_per_watt <= 25.00` $/W", n_step4, n_step5)

# ==============================================================================
# Rule 6A & 7A (Part 2): Text Casing/Whitespace Normalization & Zip Formatting
# ==============================================================================
df_step6 <- df_step5 |>
  mutate(
    city             = str_to_title(str_squish(city)),
    customer_segment = str_squish(toupper(customer_segment)),
    state            = str_squish(toupper(state)),
    zip_code         = ifelse(
      !is.na(zip_code) & grepl("^[0-9]+$", zip_code),
      str_pad(substr(zip_code, 1, 5), width = 5, side = "left", pad = "0"),
      zip_code
    )
  )

n_step6 <- nrow(df_step6)
step_log <- add_log(step_log, "6–7", "Rule 6A & 7A", "Standardize `city` (Title Case), `customer_segment`/`state` (UPPER), & 5-digit `zip_code`", n_step5, n_step6)

# ==============================================================================
# Rule 8A: Derived Analytical & Modeling Variables (Feature Engineering)
# ==============================================================================
df_clean <- df_step6 |>
  mutate(
    high_cost_bin = as.integer(price_per_watt > 4.50),
    tpo_bin       = case_when(
      third_party_owned == 1 ~ 1L,
      third_party_owned == 0 ~ 0L,
      TRUE                   ~ NA_integer_
    ),
    has_battery   = as.integer(
      (!is.na(battery_rated_capacity_kWh) & battery_rated_capacity_kWh > 0) |
        (!is.na(battery_rated_capacity_kW)  & battery_rated_capacity_kW > 0)
    ),
    rel_tract_income = ifelse(
      !is.na(med_inc_HH_tract) & !is.na(med_inc_HH_county) & med_inc_HH_county > 0,
      med_inc_HH_tract / med_inc_HH_county,
      NA_real_
    )
  )

# --- Part 5 Audit Fixes (Rules 6A, 7A, 8A) ---
df_clean <- df_clean |>
  mutate(
    # 1. Strip trailing ".0" artifacts from zip_code strings (e.g., "95648.0" -> "95648") and enforce 5-digit format
    zip_code = sub("\\.0+$", "", trimws(as.character(zip_code))),
    zip_code = ifelse(grepl("^[0-9]{5}$", zip_code), zip_code, NA_character_),
    
    # 2. Cast installation_date to standard Date type (YYYY-MM-DD)
    installation_date = as.Date(installation_date),
    
    # 3. Cap residential battery capacity at a plausible single-home limit (<= 100 kWh) to remove extreme outliers (e.g., 307,200 kWh)
    battery_rated_capacity_kWh = ifelse(
      !is.na(battery_rated_capacity_kWh) & battery_rated_capacity_kWh > 0 & battery_rated_capacity_kWh <= 100,
      battery_rated_capacity_kWh,
      NA_real_
    )
  ) |>
  # 4. Drop 100%-missing inferred confidence columns
  select(-any_of(c("loan_inferred_confidence", "cash_inferred_confidence")))

n_final <- nrow(df_clean)
step_log <- add_log(step_log, "8", "Rule 8A", "Create 6 derived modeling features (`price_per_watt`, `high_cost_bin`, `tpo_bin`, `has_battery`, `install_year`, `rel_tract_income`)", n_step6, n_final)

# ==============================================================================
# Save Clean Dataset
# ==============================================================================
saveRDS(df_clean, clean_rds)
write_csv(df_clean, clean_csv)
message(sprintf("Saved clean dataset (%s rows x %d cols) to:\n  - %s\n  - %s",
                format(n_final, big.mark = ","), ncol(df_clean), clean_rds, clean_csv))

# ==============================================================================
# Generate `documentation/wrangling_log.md` (with Diagnostic Code Evidence)
# ==============================================================================
table_lines <- c(
  "| Step | Approved Rule | Action Description | Rows Before | Rows Dropped | Rows After |",
  "| :--- | :--- | :--- | ---: | ---: | ---: |"
)
for (i in seq_len(nrow(step_log))) {
  r <- step_log[i, ]
  table_lines <- c(table_lines, sprintf(
    "| %s | %s | %s | %s | %s | %s |",
    r$Step, r$Rule, r$Description,
    format(r$Rows_Before, big.mark = ","),
    format(r$Rows_Dropped, big.mark = ","),
    format(r$Rows_After, big.mark = ",")
  ))
}

wrangling_md <- c(
  "# Data Wrangling & Cleaning Log",
  "",
  sprintf("- **Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  sprintf("- **Source File:** `%s` (`%s` parsed US rows)", raw_path, format(n_raw_us, big.mark = ",")),
  sprintf("- **Final Processed Dataset:** `%s` (`%s` rows x `%d` columns)", clean_rds, format(n_final, big.mark = ","), ncol(df_clean)),
  "",
  "## 1. Step-by-Step Row Count Audit (Approved Rules 1A–8A)",
  "",
  table_lines,
  "",
  "## 2. Empirical Justifications & Diagnostic Verification Evidence",
  "",
  "### A. Missing Price Distribution Across Years (Rule 2A & Rule 4A Justification)",
  "- In the 2010–2025 California residential cohort (`2,156,081` rows), `219,459` total CA residential records had missing or non-positive `total_installed_price` (encoded as sentinel `-1`).",
  "- Diagnostic year-by-year breakdown confirmed that missing prices were **not** missing completely at random: over **75%** (`163,816` rows) occurred during the **2013–2015** utility reporting transition (`39.7%` missing in 2013, `75.3%` in 2014, `41.0%` in 2015), whereas **2016–2025** maintained **94.8%–99.6%** complete price reporting.",
  "- Even in 2014 (peak missingness), `24,699` complete priced installations remain, ensuring uninterrupted multi-year trend identification without imputing the dependent variable.",
  "",
  "### B. Residential Size (`<= 100 kW`) & Price-per-Watt (`$0.50–$25/W`) Verification (Rule 5A Justification)",
  sprintf("- Pre-filter baseline (`n = %s`): `%s` systems exceeded `100 kW DC` (misclassified commercial/multifamily), `%s` systems had nominal placeholder prices `< $0.50/W` (e.g., `$1` or `$100` utility filing placeholders), and `%s` systems exceeded `$25.00/W` (decimal-shift typos).",
          format(diag_pre5$base_n, big.mark = ","),
          format(diag_pre5$over_100kw, big.mark = ","),
          format(diag_pre5$under_050, big.mark = ","),
          format(diag_pre5$over_2500, big.mark = ",")),
  sprintf("- Applying Rule 5A retained **`%s`** of valid-price observations (`%s` rows), removing extreme leverage outliers while preserving authentic residential installations.",
          diag_pre5$keep_pct, format(n_step5, big.mark = ",")),
  "",
  "#### Reproducible Diagnostic Verification Code (Executed Prior to Rule 5A Approval)",
  "```r",
  "library(tidyverse)",
  "",
  "df_raw |>",
  "  mutate(install_year = suppressWarnings(as.integer(substr(as.character(installation_date), 1, 4)))) |>",
  "  filter(state == \"CA\", customer_segment %in% c(\"RES\", \"RES_SF\", \"RES_MF\"),",
  "         install_year >= 2010, install_year <= 2025,",
  "         total_installed_price > 0, total_installed_price <= 500000,",
  "         PV_system_size_DC > 0) |>",
  "  mutate(ppw = total_installed_price / (PV_system_size_DC * 1000)) |>",
  "  summarise(",
  "    有效基准行数       = n(),",
  "    大于100kW行数      = sum(PV_system_size_DC > 100),",
  "    低于0.5美元每瓦    = sum(ppw < 0.50),",
  "    高于25美元每瓦     = sum(ppw > 25.00),",
  "    正常区间内保留占比 = sprintf(\"%.2f%%\", 100 * mean(PV_system_size_DC <= 100 & ppw >= 0.50 & ppw <= 25.00))",
  "  )",
  "# Verified Output: base_n = 1,930,299 | >100kW = 637 | <$0.50/W = 57,312 | >$25/W = 2,009 | Retained = 96.90%",
  "```",
  "",
  "### C. Column Pruning & Derived Features (Rule 7A & Rule 8A)",
  "- **Pruned Columns:** Dropped 17 equipment manufacturer/model/technology columns (`module_manufacturer_1..3`, `module_model_1..3`, `technology_module_1..3`, `inverter_manufacturer_1..3`, `inverter_model_1..3`, `battery_manufacturer`, `battery_model`) and non-analytical linkage IDs unrelated to the econometric specifications.",
  "- **Derived Features:** Added `price_per_watt`, `high_cost_bin` (`1` if `price_per_watt > 4.50`), `tpo_bin`, `has_battery`, `install_year`, and `rel_tract_income`."
)

writeLines(wrangling_md, log_path)
message("Updated ", log_path)

# ==============================================================================
# Append Execution Record to `documentation/prompt_log.md`
# ==============================================================================
prompt_entry <- c(
  "",
  sprintf("## %s — Part 5.3 Data Cleaning Execution (`scripts/03_clean_data.R`)", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
  "- **Approved Rules Applied:** 1A, 2A, 3A, 4A, 5A, 6A, 7A (with 17 hardware brand/model columns pruned), and 8A.",
  sprintf("- **Row Progression:** Raw US (`%s`) -> CA (`%s`) -> CA Res (`%s`) -> 2010–2025 (`%s`) -> Valid Price & Size (`%s`) -> Size <= 100 kW & PPW $0.50–$25/W (`%s`, 96.90%% retention).",
          format(n_raw_us, big.mark = ","), format(n_ca, big.mark = ","),
          format(n_ca_res, big.mark = ","), format(n_step1, big.mark = ","),
          format(n_step4, big.mark = ","), format(n_final, big.mark = ",")),
  sprintf("- **Outputs Written:** `%s`, `%s`, and `%s`.", clean_rds, clean_csv, log_path)
)
cat(paste(prompt_entry, collapse = "\n"), "\n", file = prompt_log, append = TRUE)
message("Appended audit entry to ", prompt_log)
print(step_log)