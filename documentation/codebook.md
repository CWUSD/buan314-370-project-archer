# Data Codebook — Cleaned California Residential PV Dataset (2010–2025)

- **Generated:** 2026-12-06 PST
- **Dataset File:** `data/processed/ca_res_solar_2010_2025_clean.rds` (and `.csv` mirror)
- **Dimensions:** `1,870,496` rows x `21` columns
- **Cleaning Rules Applied:** Rules `1A–8A` documented in `documentation/cleaning_plan.md` and `documentation/wrangling_log.md`.

## Variable Dictionary & Empirical Distributions

| Variable | Source Column | Role | R Type | Unit / Coding | Missing Rate | Empirical Range / Top Values | Definition & Formula |
| :--- | :--- | :--- | :--- | :--- | ---: | :--- | :--- |
| `data_provider_1` | `data_provider_1` | Identifier | `character` | Text | 0.00% | 6 distinct; Top: California Public Utilities Commission (1,838,267), Los Angeles Department of Water & Power (30,017), Imperial Irrigation District (1,598) | Primary reporting utility or state incentive program administrator (LBNL source). |
| `system_ID_1` | `system_ID_1` | Identifier | `character` | Text | 0.00% | 1,870,472 distinct; Top: 1B4320B-200481 (1), 1B4320B-200534 (1), 1B4320BPV-200001 (1) | Unique system installation ID assigned by primary data provider (`NA` if unreported). |
| `installation_date` | `installation_date` | Time | `Date` | YYYY-MM-DD | 0.00% | 5,545 distinct; Top: 2023-06-23 (3,767), 2023-06-26 (3,047), 2023-06-22 (2,930) | System interconnection or installation completion date cast to standard `Date` type. |
| `install_year` | Derived (`installation_date`) | Time / Feature | `integer` | Integer (2010–2025) | 0.00% | Min: 2010 | Med: 2021 | Mean: 2019.92 | Max: 2025 | Derived 4-digit installation year extracted from `installation_date` (Rule 1A & 8A). |
| `state` | `state` | Geography | `character` | Text (`CA`) | 0.00% | 1 distinct; Top: CA (1,870,496) | State code filtered strictly to California (`CA`). |
| `city` | `city` | Geography | `character` | Title Case Text | 0.00% | 1,379 distinct; Top: San Diego (90,916), Bakersfield (62,361), Fresno (52,286) | Standardized municipality name (`str_to_title(str_squish(city))`, Rule 6A). |
| `zip_code` | `zip_code` | Geography | `character` | 5-Digit Text | 0.00% | 2,333 distinct; Top: 95648 (12,423), 92584 (12,064), 93727 (11,157) | Clean 5-digit California ZIP code with trailing `.0` stripped and leading zeros preserved (Rule 6A). |
| `customer_segment` | `customer_segment` | Cohort | `character` | `RES`, `RES_SF`, `RES_MF` | 0.00% | 3 distinct; Top: RES_SF (1,720,844), RES_MF (88,923), RES (60,729) | Residential customer segment: general residential, single-family, or multi-family. |
| `PV_system_size_DC` | `PV_system_size_DC` | Predictor (X) | `numeric` | kW DC | 0.00% | Min: 0.20 | Med: 5.94 | Mean: 6.73 | Max: 100.00 | Total DC nameplate capacity of the PV array; filtered to `(0, 100]` kW DC (Rule 5A). |
| `total_installed_price` | `total_installed_price` | Raw Outcome | `numeric` | USD ($) | 0.00% | Min: 500.00 | Med: 25,018.00 | Mean: 29,074.62 | Max: 500,000.00 | Total pre-incentive installed system price; filtered to `(0, 500,000]` USD (Rule 4A). |
| `rebate_or_grant` | `rebate_or_grant` | Control | `numeric` | USD ($) | 0.19% | Min: 0.00 | Med: 0.00 | Mean: 357.99 | Max: 273,341.00 | Direct cash rebate or grant received (`NA` if unreported or `-1` in raw file). |
| `third_party_owned` | `third_party_owned` | Raw Ownership | `numeric` | 0 / 1 / NA | 0.09% | 0: 1,228,019 | 1: 640,791 (Mean: 0.343) | LBNL indicator for third-party ownership (lease/PPA = 1, host-owned = 0). |
| `battery_rated_capacity_kW` | `battery_rated_capacity_kW` | Storage Spec | `numeric` | kW | 84.04% | Min: 0.00 | Med: 6.00 | Mean: 8.66 | Max: 1,054.35 | Rated continuous power capacity of paired battery storage (`NA` if none/unreported). |
| `battery_rated_capacity_kWh` | `battery_rated_capacity_kWh` | Storage Spec | `numeric` | kWh | 89.97% | Range: `(0, 100]` kWh (Med: 13.50; Max: 100.00) | Rated energy storage capacity of paired battery storage; capped at `<= 100 kWh` for single-home plausibility (`NA` if none/unreported/outlier, Rule 7A). |
| `med_inc_HH_tract` | `med_inc_HH_tract` | Socioeconomic | `numeric` | `$1,000 USD` (2025$, $10k bin lower bound) | 7.63% | Min: $0k | Med: $110k ($110,000) | Mean: $115.8k | Max: $200k | Census tract median household income matched by LBNL in `$1,000 USD` units (`NA` if unreported). |
| `med_inc_HH_county` | `med_inc_HH_county` | Socioeconomic | `numeric` | `$1,000 USD` (2025$, $10k bin lower bound) | 6.78% | Min: $40k | Med: $90k ($90,000) | Mean: $93.4k | Max: $160k | County median household income matched by LBNL in `$1,000 USD` units (`NA` if unreported). |
| `price_per_watt` | `total_installed_price / (PV_system_size_DC * 1000)` | Primary Outcome (Y) | `numeric` | $/W DC | 0.00% | Min: 0.50 | Med: 4.25 | Mean: 4.48 | Max: 25.00 | Derived unit installed cost; bounded `[0.50, 25.00]` $/W DC (Rule 5A & 8A). |
| `high_cost_bin` | `price_per_watt > 4.50` | Binary Outcome (Y) | `integer` | 0 / 1 Integer | 0.00% | 0: 1,057,422 | 1: 813,074 (Mean: 0.435) | Derived high-cost indicator: `1` if `price_per_watt > 4.50`, `0` otherwise (Rule 8A). |
| `tpo_bin` | `third_party_owned` | Predictor (X) | `integer` | 0 / 1 Integer | 0.09% | 0: 1,228,019 | 1: 640,791 (Mean: 0.343) | Derived third-party ownership binary: `1` if `third_party_owned == 1`, `0` if `0`, else `NA` (Rule 8A). |
| `has_battery` | `battery_rated_capacity_kWh > 0 \| kW > 0` | Predictor (X) | `integer` | 0 / 1 Integer | 0.00% | 0: 1,572,034 | 1: 298,462 (Mean: 0.160) | Derived storage indicator: `1` if paired with battery storage, `0` otherwise (Rule 8A). |
| `rel_tract_income` | `med_inc_HH_tract / med_inc_HH_county` | Predictor (X) | `numeric` | Ratio | 7.63% | Min: 0.00 | Med: 1.22 | Mean: 1.25 | Max: 3.33 | Derived relative neighborhood income ratio (Rule 8A). |