# Research Proposal & Viability Scorecard (Milestone 1)

## 1. Three Business Problem Statements

### Descriptive (What happened?)
A residential solar program manager at a California clean-energy financing agency needs to examine how installed price per watt ($/W DC) varied across installation year, DC system size (kW), ownership model (third-party-owned vs. host-owned), and battery storage co-installation across individual California residential PV installations (`RES`, `RES_SF`, `RES_MF`) from 2010 to 2025, so the agency can set realistic financing caps and consumer price benchmarks.

### Predictive (What could happen?)
At the moment a California homeowner submits a solar installation application (before final construction cost is realized), the program manager wants two estimates for each individual California residential PV installation from planned system specifications (`PV_system_size_DC` in kW, third-party ownership status, battery storage inclusion, residential segment, and utility/county): (1) **Regression:** the expected installed price per watt (in $/W DC), and (2) **Classification:** whether the installation will be a high-cost system exceeding $4.50/W DC (yes or no), so the agency can flag overpriced quotes for pre-approval review.

### Prescriptive (What should be done?)
Given those predicted prices and high-cost probabilities, how should the program manager allocate a fixed annual rebate and subsidized-loan budget across residential system-size tiers, ownership models, and battery-paired installations in California, in order to maximize total supported residential solar capacity (in kW DC), subject to a fixed annual program budget ceiling and keeping the share of funded installations exceeding $4.50/W under 15%?

## 2. Viability Scorecard (LBNL Tracking the Sun)

| Criterion | Rating | Evidence |
| :--- | :---: | :--- |
| Access | Pass | Freely downloadable from Lawrence Berkeley National Laboratory (`https://emp.lbl.gov/tracking-the-sun`) without login or fee; downloaded to `data/raw/`. |
| License | Pass | Public U.S. DOE / LBNL research dataset permitting academic use and citation; raw CSV (>50 MB) excluded from Git via `.gitignore` with download/provenance documentation. |
| Relevance | Pass | Contains installed price, DC system size, installation date, third-party ownership, battery capacity, and residential customer segment needed for `price_per_watt` and `high_cost_bin`. |
| Granularity | Pass | One row equals one individual installed solar PV system. |
| Size | Pass | Over 2.15 million California residential installations (2010–2025), exceeding the 500-row minimum. |
| Variable mix | Pass | Numeric variables (`price_per_watt`, `PV_system_size_DC`, `install_year`, `battery_rated_capacity_kWh`) and binary/categorical variables (`customer_segment`, `tpo_bin`, `has_battery`, `high_cost_bin`). |
| Correlation | Pass | Pairwise correlation screening confirms $|r| \ge 0.20$ between both targets (`price_per_watt`, `high_cost_bin`) and primary drivers (`install_year`, `has_battery`, `PV_system_size_DC`). |
| Documentation | Pass | Official LBNL *Tracking the Sun* Data Dictionary / Codebook accompanies the release. |
| Provenance | Pass | Collected and standardized directly by Lawrence Berkeley National Laboratory from state agencies, utilities, and incentive programs. |
| Privacy and ethics | Pass | Publicly anonymized installation records with no homeowner names, street addresses, or contact details. |
| Room to grow | Pass | Policy levers (rebate/grant amounts, system-size tiers, battery storage support, and $/W caps) are directly represented in the dataset. |

**Decision:** **GO** (All 11 criteria rated Pass; 0 Fails).
