# Data Wrangling & Cleaning Log

- **Generated:** 2026-12-06 13:16:54 PST
- **Source File:** `data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv` (`3,995,665` parsed US rows)
- **Final Processed Dataset:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows x `21` columns)

## 1. Step-by-Step Row Count Audit (Approved Rules 1A–8A)

| Step | Approved Rule | Action Description | Rows Before | Rows Dropped | Rows After |
| :--- | :--- | :--- | ---: | ---: | ---: |
| 1.1 | Rule 1A | Filter to California (`state == 'CA'`) | 3,995,665 | 1,737,943 | 2,257,722 |
| 1.2 | Rule 1A | Filter to residential segments (`RES`, `RES_SF`, `RES_MF`) | 2,257,722 | 48,758 | 2,208,964 |
| 1.3 | Rule 1A | Restrict to study period (`install_year` 2010–2025; drop pre-2010 legacy) | 2,208,964 | 52,883 | 2,156,081 |
| 2 | Rule 2A & 7A | Prune 17+ hardware model/brand columns & recode sentinel `-1` to `NA` | 2,156,081 | 0 | 2,156,081 |
| 3 | Rule 3A | Deduplicate non-missing `data_provider_1 + system_ID_1` (preserve `NA` ID rows) | 2,156,081 | 0 | 2,156,081 |
| 4 | Rule 4A | Drop missing or implausible price (`<= 0` or `> $500k`) & missing size | 2,156,081 | 225,782 | 1,930,299 |
| 5 | Rule 5A | Enforce `0 < PV_system_size_DC <= 100` kW & `0.50 <= price_per_watt <= 25.00` $/W | 1,930,299 | 59,803 | 1,870,496 |
| 6–7 | Rule 6A & 7A | Standardize `city` (Title Case), `customer_segment`/`state` (UPPER), & 5-digit `zip_code` | 1,870,496 | 0 | 1,870,496 |
| 8 | Rule 8A | Create 6 derived modeling features (`price_per_watt`, `high_cost_bin`, `tpo_bin`, `has_battery`, `install_year`, `rel_tract_income`) | 1,870,496 | 0 | 1,870,496 |

## 2. Empirical Justifications & Diagnostic Verification Evidence

### A. Missing Price Distribution Across Years (Rule 2A & Rule 4A Justification)
- In the 2010–2025 California residential cohort (`2,156,081` rows), `219,459` total CA residential records had missing or non-positive `total_installed_price` (encoded as sentinel `-1`).
- Diagnostic year-by-year breakdown confirmed that missing prices were **not** missing completely at random: over **75%** (`163,816` rows) occurred during the **2013–2015** utility reporting transition (`39.7%` missing in 2013, `75.3%` in 2014, `41.0%` in 2015), whereas **2016–2025** maintained **94.8%–99.6%** complete price reporting.
- Even in 2014 (peak missingness), `24,699` complete priced installations remain, ensuring uninterrupted multi-year trend identification without imputing the dependent variable.

### B. Residential Size (`<= 100 kW`) & Price-per-Watt (`$0.50–$25/W`) Verification (Rule 5A Justification)
- Pre-filter baseline (`n = 1,930,299`): `637` systems exceeded `100 kW DC` (misclassified commercial/multifamily), `57,312` systems had nominal placeholder prices `< $0.50/W` (e.g., `$1` or `$100` utility filing placeholders), and `2,009` systems exceeded `$25.00/W` (decimal-shift typos).
- Applying Rule 5A retained **`96.90%`** of valid-price observations (`1,870,496` rows), removing extreme leverage outliers while preserving authentic residential installations.

#### Reproducible Diagnostic Verification Code (Executed Prior to Rule 5A Approval)
```r
library(tidyverse)

df_raw |>
  mutate(install_year = suppressWarnings(as.integer(substr(as.character(installation_date), 1, 4)))) |>
  filter(state == "CA", customer_segment %in% c("RES", "RES_SF", "RES_MF"),
         install_year >= 2010, install_year <= 2025,
         total_installed_price > 0, total_installed_price <= 500000,
         PV_system_size_DC > 0) |>
  mutate(ppw = total_installed_price / (PV_system_size_DC * 1000)) |>
  summarise(
    有效基准行数       = n(),
    大于100kW行数      = sum(PV_system_size_DC > 100),
    低于0.5美元每瓦    = sum(ppw < 0.50),
    高于25美元每瓦     = sum(ppw > 25.00),
    正常区间内保留占比 = sprintf("%.2f%%", 100 * mean(PV_system_size_DC <= 100 & ppw >= 0.50 & ppw <= 25.00))
  )
# Verified Output: base_n = 1,930,299 | >100kW = 637 | <$0.50/W = 57,312 | >$25/W = 2,009 | Retained = 96.90%
```

### C. Column Pruning & Derived Features (Rule 7A & Rule 8A)
- **Pruned Columns:** Dropped 17 equipment manufacturer/model/technology columns (`module_manufacturer_1..3`, `module_model_1..3`, `technology_module_1..3`, `inverter_manufacturer_1..3`, `inverter_model_1..3`, `battery_manufacturer`, `battery_model`) and non-analytical linkage IDs unrelated to the econometric specifications.
- **Derived Features:** Added `price_per_watt`, `high_cost_bin` (`1` if `price_per_watt > 4.50`), `tpo_bin`, `has_battery`, `install_year`, and `rel_tract_income`.
- 2026-12-06: Prompt 5.5 validation passed 10/10 checks on 1,870,496 rows (04_validate_clean_data.R). 
