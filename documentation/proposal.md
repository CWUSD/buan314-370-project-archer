# Research Proposal & Viability Scorecard (Milestone 1)

## 1. Three Business Problem Statements

- **Descriptive:** A residential solar financing program manager needs to see how installed price per watt ($/W DC) and installed capacity changed across California residential PV systems from 2010 to 2025, compared across ownership model (host owned vs third party owned), battery storage pairing, and census tract relative income group (tract median household income relative to county median in the installation year: below 80%, 80% to 120% split into 80% to 100% and 100% to 120% for detail, above 120%), to set realistic financing caps and consumer price benchmarks.
- **Predictive:** At the moment a homeowner submits a solar installation application, before final construction cost is known, the program manager wants two estimates for each California residential PV installation from planned system size (kW DC), ownership model, battery storage inclusion, installation year, and census tract income characteristics: (1) regression, the expected installed price per watt ($/W DC); (2) classification, whether the installation will be a high cost system, defined as price per watt above $4.50/W (yes or no), so overpriced quotes can be flagged for preapproval review.
- **Prescriptive:** Given those predictions, how should the program manager allocate a fixed annual financing and subsidy budget across residential installations to maximize total supported capacity (kW DC), subject to keeping the share of funded installations above $4.50/W below 15% and keeping the share of funded installations in low income census tracts (below 80% of county median income) at or above their current 12.81% share of installations?

*Statements revised December 6, 2026 to add census tract income strata; core metrics unchanged from Milestone 1.*

## 2. Viability Scorecard (LBNL Tracking the Sun)

| Criterion | Rating | Evidence |
| :--- | :---: | :--- |
| Access | Pass | Freely downloadable from Lawrence Berkeley National Laboratory (`https://emp.lbl.gov/tracking-the-sun`) without login or fee; downloaded to `data/raw/`. |
| License | Pass | Public U.S. DOE / LBNL research dataset permitting academic use and citation; raw CSV (>50 MB) excluded from Git via `.gitignore` with download/provenance documentation. |
| Relevance | Pass | Contains installed price, DC system size, installation date, third-party ownership, battery capacity, and residential customer segment needed for `price_per_watt` and `high_cost_bin`. |
| Granularity | Pass | One row equals one individual installed solar PV system. |
| Size | Pass | Over 2.15 million California residential installations (2010–2025), exceeding the 500-row minimum. |
| Variable mix | Pass | Numeric variables (`price_per_watt`, `PV_system_size_DC`, `install_year`, `battery_rated_capacity_kWh`) and binary/categorical variables (`customer_segment`, `tpo_bin`, `has_battery`, `high_cost_bin`). |
| Correlation | Pass | price_per_watt with has_battery r=0.24; high_cost_bin with has_battery r=0.18, with tpo_bin r=0.14; Part 8 uses multivariable models.
| Documentation | Pass | Official LBNL *Tracking the Sun* Data Dictionary / Codebook accompanies the release. |
| Provenance | Pass | Collected and standardized directly by Lawrence Berkeley National Laboratory from state agencies, utilities, and incentive programs. |
| Privacy and ethics | Pass | Publicly anonymized installation records with no homeowner names, street addresses, or contact details. |
| Room to grow | Pass | Policy levers (rebate/grant amounts, system-size tiers, battery storage support, and $/W caps) are directly represented in the dataset. |

**Decision:** **GO** (All 11 criteria rated Pass; 0 Fails).
