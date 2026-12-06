# Data Codebook — Cleaned California Residential PV Dataset (2010–2025)

- **Generated:** 2026-12-06 13:17:16 PST
- **Dataset File:** `data/processed/ca_res_solar_2010_2025_clean.rds` (and `.csv` mirror)
- **Dimensions:** `1,870,496` rows x `21` columns
- **Cleaning Rules Applied:** Rules `1A–8A` documented in `documentation/wrangling_log.md`.

## Variable Dictionary & Empirical Distributions

| Variable | Role | R Type | Unit / Coding | Missing Rate | Empirical Range / Top Values | Definition & Formula |
| :--- | :--- | :--- | :--- | ---: | :--- | :--- |
| `data_provider_1` | Identifier | `character` | Text | 0.00% | 6 distinct; Top: California Public Utilities Commission (1,838,267), Los Angeles Department of Water & Power (   30,017), Imperial Irrigation District (    1,598) | Primary reporting utility or state incentive program administrator (LBNL source). |
| `system_ID_1` | Identifier | `character` | Text | 0.00% | 1,870,472 distinct; Top: 1B4320B-200481 (1), 1B4320B-200534 (1), 1B4320BPV-200001 (1) | Unique system installation ID assigned by primary data provider (`NA` if unreported). |
| `installation_date` | Time | `Date` | YYYY-MM-DD (Text) | 0.00% | 5,545 distinct; Top: 2023-06-23 (3,767), 2023-06-26 (3,047), 2023-06-22 (2,930) | System interconnection or installation completion date. |
| `install_year` | Time / Feature | `integer` | Integer (2010–2025) | 0.00% | Min: 2010.00 | Med: 2021.00 | Mean: 2019.92 | Max: 2025.00 | Derived 4-digit installation year extracted from `installation_date` (Rule 1A & 8A). |
| `state` | Geography | `character` | Text (`CA`) | 0.00% | 1 distinct; Top: CA (1,870,496) | State code filtered strictly to California (`CA`). |
| `city` | Geography | `character` | Title Case Text | 0.00% | 1,379 distinct; Top: San Diego (90,916), Bakersfield (62,361), Fresno (52,286) | Standardized municipality name (`str_to_title(str_squish(city))`, Rule 6A). |
| `zip_code` | Geography | `character` | 5-Digit Text | 0.03% | 1,836 distinct; Top: 95648 (12,423), 92584 (12,064), 93727 (11,157) | 5-digit California ZIP code preserved with leading zeros (Rule 7A). |
| `customer_segment` | Cohort | `character` | `RES`, `RES_SF`, `RES_MF` | 0.00% | 3 distinct; Top: RES_SF (1,720,844), RES_MF (   88,923), RES (   60,729) | Residential customer segment: general residential, single-family, or multi-family. |
| `PV_system_size_DC` | Predictor (X) | `numeric` | kW DC | 0.00% | Min: 0.20 | Med: 5.94 | Mean: 6.73 | Max: 100.00 | Total DC nameplate capacity of the PV array; filtered to `(0, 100]` kW DC (Rule 5A). |
| `total_installed_price` | Raw Outcome | `numeric` | USD ($) | 0.00% | Min: 500.00 | Med: 25018.00 | Mean: 29074.62 | Max: 500000.00 | Total pre-incentive installed system price; filtered to `(0, 500,000]` USD (Rule 4A). |
| `rebate_or_grant` | Control | `numeric` | USD ($) | 0.19% | Min: 0.00 | Med: 0.00 | Mean: 357.99 | Max: 273341.00 | Direct cash rebate or grant received (`NA` if unreported or `-1` in raw file). |
| `third_party_owned` | Raw Ownership | `numeric` | 0 / 1 / NA | 0.09% | 0: 1,228,019 | 1: 640,791 (Mean: 0.343) | LBNL indicator for third-party ownership (lease/PPA = 1, host-owned = 0). |
| `battery_rated_capacity_kW` | Storage Spec | `numeric` | kW | 84.04% | Min: 0.00 | Med: 6.00 | Mean: 8.66 | Max: 1054.35 | Rated continuous power capacity of paired battery storage (`NA` if none/unreported). |
| `battery_rated_capacity_kWh` | Storage Spec | `numeric` | kWh | 90.01% | Min: 0.10 | Med: 13.50 | Mean: 15.52 | Max: 100.00 | Rated energy storage capacity of paired battery storage (`NA` if none/unreported). |
| `med_inc_HH_tract` | Socioeconomic | `numeric` | USD ($) | 7.63% | Min: 0.00 | Med: 110.00 | Mean: 115.80 | Max: 200.00 | Census tract median household income matched by LBNL (`NA` if unreported). |
| `med_inc_HH_county` | Socioeconomic | `numeric` | USD ($) | 6.78% | Min: 40.00 | Med: 90.00 | Mean: 93.38 | Max: 160.00 | County median household income matched by LBNL (`NA` if unreported). |
| `price_per_watt` | Primary Outcome (Y) | `numeric` | $/W DC | 0.00% | Min: 0.50 | Med: 4.25 | Mean: 4.48 | Max: 25.00 | Derived unit installed cost: `total_installed_price / (PV_system_size_DC * 1000)`; bounded `[0.50, 25.00]` (Rule 5A & 8A). |
| `high_cost_bin` | Binary Outcome (Y) | `integer` | 0 / 1 Integer | 0.00% | 0: 1,057,422 | 1: 813,074 (Mean: 0.435) | Derived high-cost indicator: `1` if `price_per_watt > 4.50`, `0` otherwise (Rule 8A). |
| `tpo_bin` | Predictor (X) | `integer` | 0 / 1 Integer | 0.09% | 0: 1,228,019 | 1: 640,791 (Mean: 0.343) | Derived third-party ownership binary: `1` if `third_party_owned == 1`, `0` if `0`, else `NA` (Rule 8A). |
| `has_battery` | Predictor (X) | `integer` | 0 / 1 Integer | 0.00% | 0: 1,572,034 | 1: 298,462 (Mean: 0.160) | Derived storage indicator: `1` if `battery_rated_capacity_kWh > 0` or `kW > 0`, `0` otherwise (Rule 8A). |
| `rel_tract_income` | Predictor (X) | `numeric` | Ratio | 7.63% | Min: 0.00 | Med: 1.22 | Mean: 1.25 | Max: 3.33 | Derived relative neighborhood income: `med_inc_HH_tract / med_inc_HH_county` (Rule 8A). |

### Part 8 Modeling Derived Predictors (Created in `scripts/08_models.R`)

| Variable | Type | Coding / Definition | Reference Category / Notes |
| :--- | :--- | :--- | :--- |
| `income_band` | Factor (4 levels) | Categorized from `rel_tract_income`: `< 80% (Low Income)` (`< 0.80`), `80% to 100%` (`0.80–1.00`), `100% to 120%` (`> 1.00–1.20`), `> 120% (High Income)` (`> 1.20`); rows with `NA` excluded from modeling (`n = 142,721`) | Reference level: `> 120% (High Income)` |
| `post_nem3` | Binary integer (`0/1`) | `1` = `install_year >= 2023` (post-NEM 3.0 regime), `0` = `install_year < 2023` (pre-NEM 3.0 regime) | Reference level: `0` (`2010–2022`) |
