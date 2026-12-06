# Data Cleaning Plan (Prompt 5.2)

| Rule ID | Target Column(s) | Issue Identified in Raw Audit | Decision | Rationale |
| :--- | :--- | :--- | :--- | :--- |
| **Rule 1A** | `state`, `customer_segment`, `installation_date` | Multi-state, commercial/utility, and pre-2010 legacy rows | Keep `CA`, `RES`/`RES_SF`/`RES_MF`, and `install_year` in `2010–2025`; cast `installation_date` to `Date` | Align strictly with the 16-year California residential study scope and standard date format |
| **Rule 2A** | Hardware model/brand columns, sentinel `-1` values | 17+ high-cardinality hardware columns and `-1` missing-value codes | Prune unused hardware columns; recode sentinel `-1` values to `NA` | Reduce dimensionality and prevent numeric placeholders from skewing summaries |
| **Rule 3A** | `data_provider_1`, `system_ID_1` | Potential duplicate utility/program submissions | Deduplicate on non-missing `data_provider_1 + system_ID_1` (preserve `NA` ID rows) | Prevent double-counting while retaining valid records without provider IDs |
| **Rule 4A** | `total_installed_price`, `PV_system_size_DC` | Missing, `$0`, negative, or implausible prices (`> $500k`) and missing size | Drop missing/`<= 0`/`> $500k` prices and missing system sizes. Required to compute valid unit installation cost (`$/W DC`) |
| **Rule 5A** | `PV_system_size_DC`, `price_per_watt` | Non-residential capacities and extreme unit-price reporting artifacts | Enforce `0 < PV_system_size_DC <= 100` kW DC and `$0.50 <= price_per_watt <= $25.00`/W | Eliminate data-entry placeholders and non-residential scale outliers |
| **Rule 6A** | `city`, `customer_segment`, `state`, `zip_code` | Mixed casing and trailing `.0` strings in `zip_code` (e.g., `"95648.0"`) | Standardize `city` (Title Case), `customer_segment`/`state` (UPPER); strip `.0` and enforce 5-digit `zip_code` | Ensure clean categorical grouping and geographic join keys |
| **Rule 7A** | `battery_rated_capacity_kWh`, `*_confidence` | Grid-scale battery outliers (up to `307,200 kWh`) and 100%-NA confidence columns | Cap `battery_rated_capacity_kWh` at `<= 100 kWh` (else `NA`); drop `loan_inferred_confidence` and `cash_inferred_confidence` | Enforce plausible single-family residential battery limits and remove empty columns |
| **Rule 8A** | Derived features & `med_inc_HH_*` | Need modeling targets/predictors; income reported in `$1,000 USD` (`$10k` bin lower bound) | Create `price_per_watt`, `high_cost_bin` (`>$4.50/W`), `tpo_bin`, `has_battery`, `install_year`, `rel_tract_income`; document `$1,000 USD` units | Support Parts 6–9 analysis and prevent 1,000x income-scale misinterpretation |

---

## Selected findings carried into Part 7

Six findings from Q1 to Q13 are selected for visualization in Part 7. Each
finding states the sub-question it comes from, the numbers behind it, and the
figure that carries it.

1. **Low-income tracts pay higher unit prices, and third-party ownership
   costs more in every income band (Q7, Q9; fig05).** Median price per watt
   is $4.500/W in tracts below 80% of county median income against $4.223/W
   above 120%. Within every band, third-party-owned systems carry a higher
   median than host-owned systems, for example $4.64/W against $4.36/W below
   80% and $4.58/W against $4.09/W above 120%. The Q7 expectation that
   low-income tracts would pay less is contradicted by the data.
2. **Battery pairing surged after NEM 3.0 and median price rebounded (Q3;
   fig03).** The battery share rose from 11.91% in 2022 to 74.77% in 2025,
   and the median price per watt rose back to $4.612/W in 2025 after a long
   decline from $6.74/W in 2010.
3. **The low-income installation share doubled, and low-income battery
   adoption overtook high-income adoption in 2024 (Q11; fig06).** Tracts
   below 80% of county median income supplied 7.27% of installations in 2010
   and 15.41% in 2024. In 2024 their battery pairing rate, 61.91%, passed
   the high-income rate of 52.24% for the first time.
4. **Unit costs fall with system size, while a battery adds a steep premium
   (Q4, Q6; fig04).** Median price falls from $4.500/W for systems at or
   below 4 kW to $3.613/W above 15 kW. Systems with a battery carry a median
   premium of $0.950/W over solar-only systems, widest among small systems.
5. **43.47% of installations exceed the $4.50/W high-cost threshold (Q1;
   fig02).** The overall median price is $4.253/W and the distribution is
   right-skewed, so the high-cost share that Part 8 predicts is large enough
   to model and to matter for the budget rule.
6. **Battery pairing is the strongest single correlate of price, which sets
   up the multivariable models in Part 8 (Q13; fig01).** Price per watt
   correlates with has_battery at r = 0.24, and high cost correlates with
   has_battery at r = 0.18 and with third-party ownership at r = 0.14. No
   single variable reaches 0.3, so Part 8 estimates joint effects rather
   than relying on one driver. Total installed price is excluded as a
   predictor because it is the numerator of price per watt.