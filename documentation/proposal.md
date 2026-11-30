# Milestone 1: Problem Framing & Data Viability Proposal

**Student Name:** Cecilia Archer  
**Course:** BUAN 314-370 · Analytics Project Research Proposal  
**Date:** November 30, 2026  

## 1. Business Problem Statements

### 1.1 Descriptive Problem Statement
California state energy policymakers need to see how the total installed price in dollars, the price in dollars per watt, the share of systems owned by third-party companies, and the share of systems with battery storage varied by year, system size in kilowatts of direct current capacity, and household income group among residential photovoltaic systems installed in California between 2010 and 2025. Household income group is defined by the census tract median household income relative to the county median household income in the installation year, in bands below 80 percent, 80 to 100 percent, 100 to 120 percent, and above 120 percent. This shows which types of households the subsidies actually reached, and whether the subsidy design should change.

### 1.2 Predictive Problem Statement
At the time a system is contracted for installation, California state energy policymakers want to use the information known at that moment (system size in kilowatts of direct current capacity, installation year, third-party ownership status, and the census tract median household income relative to the county median household income) to estimate two things about residential photovoltaic systems installed in California between 2010 and 2025: the total installed price of the system in dollars, and whether the system includes battery storage (yes or no). This lets policymakers flag contracts with unusually high total installation costs or storage-paired configurations early, before installation is complete.

### 1.3 Prescriptive Problem Statement
With the annual subsidy budget fixed, California state energy policymakers should allocate subsidies across residential photovoltaic systems installed in California between 2010 and 2025 by household income level, providing a higher rebate in dollars per watt to low-income households (defined as households in census tracts below 80 percent of the county median household income), to maximize the number of new installations by low-income households while keeping the average subsidy cost in dollars per watt below the median subsidy cost in dollars per watt observed among California residential systems.

## 2. Viability Scorecard

| Criterion | Status | Evidence from File & Official Documentation |
| :--- | :--- | :--- |
| Access | Pass | Publicly downloadable without fee or special authorization from LBNL Tracking the Sun (`TTS_LBNL_public_file_28-Jul-2026_all.csv`). |
| License | Pass | Published by Lawrence Berkeley National Laboratory (U.S. DOE) for public research and academic coursework. |
| Relevance | Pass | Contains `total_installed_price`, `PV_system_size_DC`, `battery_rated_capacity_kWh`, `third_party_owned`, `rebate_or_grant`, `med_inc_HH_tract`, and `med_inc_HH_county`. |
| Granularity | Pass | Row-level individual system installation records (`system_ID_1`, 0 duplicates). |
| Size | Pass | 72,720 California residential rows (2010–2025), exceeding the 500-row minimum threshold. |
| Variable mix | Pass | 5+ numeric variables (`total_installed_price`, `PV_system_size_DC`, `rebate_or_grant`, `rel_income`, `year`) and 3+ categorical variables (`has_battery`, `third_party_owned`, 4-band income tier). |
| Correlation | Pass | Regression target `total_installed_price` correlates at r = 0.60 with `PV_system_size_DC`; classification target `has_battery` correlates at r = 0.27 with `year` (both >= 0.20). |
| Documentation | Pass | Official LBNL Data Dictionary / Codebook included in release archive. |
| Provenance | Pass | Compiled by LBNL from CPUC / California DG Stats and utility incentive administrator records. |
| Privacy & ethics | Pass | Anonymized public records with no PII; aggregated to ZIP code and census tract levels. |
| Room to grow | Pass | Includes policy-controllable `rebate_or_grant` ($) alongside tract-to-county income ratios for prescriptive rebate modeling. |
