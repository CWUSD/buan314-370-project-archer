# Project Prompt & Verification Log

## 1. Tool & Account Readiness Check (Prompt 0.1)

| Tool / Account | Status | Purpose in Project | Verification |
| :--- | :--- | :--- | :--- |
| R & RStudio | Ready | Data cleaning, validation, EDA, correlation, prototyping | Running scripts `01`–`06` cleanly |
| Git & GitHub | Ready | Version control & public reproducible repository | Public repo `CWUSD/buan314-370-project-archer` active |
| Overleaf (LaTeX) | Ready | Final report & slide deck compilation | Account active; synced with `output/figures/` |
| Excel / Power Query | Ready | Independent spreadsheet verification (Prompt 6.2) | Verified Q4 (`3.613`) & Q5 (`4.710`) |

---

## 2. Prompt & Verification Log

| Date | Stage | Prompt Summary (User Intent) | Key Outcome / Verification | Files Updated |
| :--- | :--- | :--- | :--- | :--- |
| 2026-11-30 | Part 0.1 | Verify RStudio, GitHub, Overleaf, and Excel readiness | Confirmed all tools operational; added readiness table above | `documentation/prompt_log.md` |
| 2026-11-30 | Part 1 | Draft descriptive, predictive, and prescriptive problem statements | Locked financing manager scope, `>$4.50/W` high-cost threshold, and census tract income strata | `documentation/proposal.md` |
| 2026-11-30 | Part 2 | Complete 11-item data feasibility scorecard | 11/11 Pass, GO decision recorded; driver correlations verified in Part 6.4 | `documentation/proposal.md` |
| 2026-11-30 | Part 3 | Initialize public repo structure, README, CLAUDE.md, and master script | Added `scripts/00_run_all.R`, `.gitkeep` files, and fixed README reproduction steps | `README.md`, `scripts/00_run_all.R` |
| 2026-11-30 | Part 4 | Document LBNL data provenance, MD5 checksum, and row reconciliation | Reconciled 3,996,415 physical lines minus 750 embedded newlines = 3,995,665 records | `documentation/data_provenance.md` |
| 2026-12-01 | Part 5 | Audit raw data, clean CA residential 2010–2025, and build codebook | Cleaned 3,995,665 rows to 1,870,496 rows (CA: 2,257,722 -> Res: 2,208,964 -> 2010–2025: 2,156,081 -> Valid price/size: 1,930,299 -> Final: 1,870,496) | `scripts/03_clean_data.R`, `documentation/wrangling_log.md`, `documentation/codebook.md` |
| 2026-12-05 | Part 6.1–6.2 | Run Q1–Q12 numeric EDA tables and verify Q4 & Q5 in Excel Power Query | Matched Q4 (`3.613`) and Q5 (`4.710`) exactly against R outputs | `scripts/05_eda_tables.R`, `documentation/eda_plan.md`, `output/tables/q01–q12` |
| 2026-12-05 | Part 6.3 | Challenge interpretation of Q7 (`<80%` vs `>120%` income $/W gap) | Evaluated 3 alternative explanations (time/battery mix, TPO appraised value, panel upgrades) and removed causal wording | `documentation/prompt_log.md` |
| 2026-12-05 | Part 6.4 | Compute Pearson/Spearman correlation matrices, heatmap, and pre/post shifts | Saved `q13`/`q14` and `fig01_correlation_heatmap.png`; attributed `>0.05` shifts to Rules 4A, 5A, and 100 kW cap | `scripts/06_correlation_matrix.R`, `output/figures/fig01_correlation_heatmap.png` |
| 2026-12-06 | Part 5.2 & 5.5 | Fix zip/battery/date/NA-column issues, add cleaning plan, and run automated assertions | Passed 8/8 automated validation checks on 1,870,496 rows (`04_validate_clean_data.R`) | `scripts/03_clean_data.R`, `scripts/04_validate_clean_data.R`, `documentation/cleaning_plan.md`, `documentation/codebook.md` || 2026-12-06 | Run Part 4 script to compute raw file checksums, verify row counts, and complete data_provenance.md | Verified MD5 checksum (`3bedcb7b9cd2120c8656211906212055`), reconciled physical vs. parsed rows (3,995,665 parsed records), and populated all 8 provenance fields. | `scripts/01_collect_and_provenance.R`, `documentation/data_provenance.md`, `documentation/prompt_log.md` | 
| 2026-12-06 | Run Prompt 5.1 raw data audit script without modifying or saving data | Audited 3,995,665 raw rows (2,208,964 CA residential rows) across 94 columns and saved column profile plus problem examples to `documentation/data_audit.md`. | `scripts/02_audit_raw_data.R`, `documentation/data_audit.md`, `documentation/prompt_log.md` | 

## 2026-12-06 13:04:17 — Part 5.3 Data Cleaning Execution (`scripts/03_clean_data.R`)
- **Approved Rules Applied:** 1A, 2A, 3A, 4A, 5A, 6A, 7A (with 17 hardware brand/model columns pruned), and 8A.
- **Row Progression:** Raw US (`3,995,665`) -> CA (`2,257,722`) -> CA Res (`2,208,964`) -> 2010–2025 (`2,156,081`) -> Valid Price & Size (`1,930,299`) -> Size <= 100 kW & PPW $0.50–$25/W (`1,870,496`, 96.90% retention).
- **Outputs Written:** `data/processed/ca_res_solar_2010_2025_clean.rds`, `data/processed/ca_res_solar_2010_2025_clean.csv`, and `documentation/wrangling_log.md`. 

## 2026-12-06 13:04:38 — Part 5.4 Codebook Generation (`scripts/04_generate_codebook.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows x `21` columns).
- **Output:** `documentation/codebook.md` with exact R types, missingness rates, empirical distributions, and derived variable formulas. 

## 2026-12-06 13:04:49 — Part 6.2 Exploratory Numerical Tables (`scripts/05_eda_tables.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows).
- **Output:** 12 numerical summary tables (`q01_outcome_ppw_distribution.csv` through `q12_missingness_sensitivity.csv`) saved in `output/tables/` with exact cell counts and `< 30` small-group flags. 
| 2026-12-06 | Part 6.4 | Build full pairwise correlation matrices (Pearson & Spearman), heatmap, and pre/post-cleaning comparison (`scripts/06_correlation_matrix.R`) | Computed 9x9 Pearson & Spearman matrices, saved `fig01_correlation_heatmap.png`, and quantified correlation shifts from raw CA residential records to the `1,870,496`-row clean dataset. | `scripts/06_correlation_matrix.R`, `output/tables/q13_*.csv`, `output/tables/q14_*.csv`, `output/figures/fig01_correlation_heatmap.png`, `documentation/prompt_log.md` | 

| 2026-12-06 | Part 7.1 | Create one project style and a fixed color per category | Okabe-Ito palette in `07_theme_and_palette.R`; category colors fixed for ownership, battery, and income band; palette exported to `output/palette.json` with sample figure `fig00_palette_sample.png` | `scripts/07_theme_and_palette.R`, `output/palette.json`, `output/figures/fig00_palette_sample.png` |
| 2026-12-06 | Part 7.2 | Prototype six report figures tied to sub-questions | fig02 (Q1), fig03 (Q3), fig04 (Q4, Q6), fig05 (Q7, Q9), fig06 (Q11), plus fig01 heat map (Q13); finding titles, labeled axes with units, source and n captions; saved as PNG and PDF | `scripts/07_eda_charts.R`, `output/figures/fig01` to `fig06` |
| 2026-12-06 | Part 7.5 | Plan the HTML versions and the explorer | All six figures planned; five interactive with stated reasons; explorer uses an income band selector and a threshold slider updating share above threshold, median, and n | `documentation/interactive_plan.md` |
| 2026-12-06 | Parts 3, 5, 6, 7 fixes | Close recheck gaps: master script coverage, validation tests, Selected findings, fig06 denominator | `00_run_all.R` now runs provenance, audit, codebook, validation, EDA, correlation, and charts; validation passes 10/10 including identifier uniqueness and categorical allowed values; fig06 shares recomputed on the all-installations denominator to match the q11 table | `scripts/00_run_all.R`, `scripts/04_validate_clean_data.R`, `scripts/07_eda_charts.R`, `documentation/eda_plan.md`, `documentation/cleaning_plan.md` || 2026-12-06 | Run Part 4 script to compute raw file checksums, verify row counts, and complete data_provenance.md | Verified MD5 checksum (`3bedcb7b9cd2120c8656211906212055`), reconciled physical vs. parsed rows (3,995,665 parsed records), and populated all 8 provenance fields. | `scripts/01_collect_and_provenance.R`, `documentation/data_provenance.md`, `documentation/prompt_log.md` | 
| 2026-12-06 | Run Prompt 5.1 raw data audit script without modifying or saving data | Audited 3,995,665 raw rows (2,208,964 CA residential rows) across 94 columns and saved column profile plus problem examples to `documentation/data_audit.md`. | `scripts/02_audit_raw_data.R`, `documentation/data_audit.md`, `documentation/prompt_log.md` | 

## 2026-12-06 13:16:54 — Part 5.3 Data Cleaning Execution (`scripts/03_clean_data.R`)
- **Approved Rules Applied:** 1A, 2A, 3A, 4A, 5A, 6A, 7A (with 17 hardware brand/model columns pruned), and 8A.
- **Row Progression:** Raw US (`3,995,665`) -> CA (`2,257,722`) -> CA Res (`2,208,964`) -> 2010–2025 (`2,156,081`) -> Valid Price & Size (`1,930,299`) -> Size <= 100 kW & PPW $0.50–$25/W (`1,870,496`, 96.90% retention).
- **Outputs Written:** `data/processed/ca_res_solar_2010_2025_clean.rds`, `data/processed/ca_res_solar_2010_2025_clean.csv`, and `documentation/wrangling_log.md`. 

## 2026-12-06 13:17:16 — Part 5.4 Codebook Generation (`scripts/04_generate_codebook.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows x `21` columns).
- **Output:** `documentation/codebook.md` with exact R types, missingness rates, empirical distributions, and derived variable formulas. 

## 2026-12-06 13:17:25 — Part 6.2 Exploratory Numerical Tables (`scripts/05_eda_tables.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows).
- **Output:** 12 numerical summary tables (`q01_outcome_ppw_distribution.csv` through `q12_missingness_sensitivity.csv`) saved in `output/tables/` with exact cell counts and `< 30` small-group flags. 
| 2026-12-06 | Part 6.4 | Build full pairwise correlation matrices (Pearson & Spearman), heatmap, and pre/post-cleaning comparison (`scripts/06_correlation_matrix.R`) | Computed 9x9 Pearson & Spearman matrices, saved `fig01_correlation_heatmap.png`, and quantified correlation shifts from raw CA residential records to the `1,870,496`-row clean dataset. | `scripts/06_correlation_matrix.R`, `output/tables/q13_*.csv`, `output/tables/q14_*.csv`, `output/figures/fig01_correlation_heatmap.png`, `documentation/prompt_log.md` | 


| 2026-12-06 | Part 8.1 | Choose the two Part 8 models and lock the predictor set before fitting | OLS for price per watt and linear probability model for high cost above $4.50/W; same five predictors for both models (system size, battery, third party ownership, census tract income band with above 120% as reference, installed 2023 or later); total installed price excluded as leakage and battery capacity excluded because it overlaps battery status; expected signs recorded before fitting | `documentation/model_results.md`, `scripts/08_models.R` |
| 2026-12-06 | Part 8.2 | Fit both models on the same complete rows and report fit measures | Model sample 1,726,144 rows after missing third party ownership and income exclusions; OLS R squared 0.1028 and RMSE $1.704/W; linear probability model R squared 0.0816, accuracy 0.6327 at 0.5 versus majority baseline 0.5651; fitted probabilities ranged from -1.203 to 0.929 with 2,958 below 0 and none above 1 | `scripts/08_models.R`, `output/tables/m01_ols_estimates.csv`, `output/tables/m02_lpm_estimates.csv`, `documentation/model_results.md` |
| 2026-12-06 | Part 8.3 | Predict three program manager scenarios from both models | Low income 5 kW solar only host owned: $4.60/W, probability 0.379; same system with battery and third party owned: $5.96/W, probability 0.827; high income 10 kW solar only host owned: $3.95/W, probability 0.232; none beyond the data range; first scenario verified by hand from the fitted equation | `output/tables/m03_scenario_predictions.csv`, `documentation/model_results.md` |
| 2026-12-06 | Part 8.4 | Create model diagnostic figures and explain sign surprises | Saved fig07 to fig09 for predicted versus actual price, residuals, and linear probability model diagnostics; third party ownership is near zero for average price in OLS but positive for high cost probability, and post NEM 3.0 is near zero in OLS and negative in the linear probability model once battery pairing is held fixed | `scripts/08_models.R`, `output/figures/fig07` to `fig09`, `documentation/model_results.md` |
| 2026-12-06 | Part 8.5 | Check interpretation sentences against estimates | Corrected four sentences that wrongly conditioned income and era effects on battery status; all slopes stated in $/W for OLS or percentage points for the linear probability model with other predictors held fixed; sign reversals for third party ownership and post NEM 3.0 explained | `documentation/model_results.md` |

| 2026-12-06 | Run Part 4 script to compute raw file checksums, verify row counts, and complete data_provenance.md | Verified MD5 checksum (`3bedcb7b9cd2120c8656211906212055`), reconciled physical vs. parsed rows (3,995,665 parsed records), and populated all 8 provenance fields. | `scripts/01_collect_and_provenance.R`, `documentation/data_provenance.md`, `documentation/prompt_log.md` | 
| 2026-12-06 | Run Prompt 5.1 raw data audit script without modifying or saving data | Audited 3,995,665 raw rows (2,208,964 CA residential rows) across 94 columns and saved column profile plus problem examples to `documentation/data_audit.md`. | `scripts/02_audit_raw_data.R`, `documentation/data_audit.md`, `documentation/prompt_log.md` | 

## 2026-12-06 14:47:25 — Part 5.3 Data Cleaning Execution (`scripts/03_clean_data.R`)
- **Approved Rules Applied:** 1A, 2A, 3A, 4A, 5A, 6A, 7A (with 17 hardware brand/model columns pruned), and 8A.
- **Row Progression:** Raw US (`3,995,665`) -> CA (`2,257,722`) -> CA Res (`2,208,964`) -> 2010–2025 (`2,156,081`) -> Valid Price & Size (`1,930,299`) -> Size <= 100 kW & PPW $0.50–$25/W (`1,870,496`, 96.90% retention).
- **Outputs Written:** `data/processed/ca_res_solar_2010_2025_clean.rds`, `data/processed/ca_res_solar_2010_2025_clean.csv`, and `documentation/wrangling_log.md`. 

## 2026-12-06 14:47:46 — Part 5.4 Codebook Generation (`scripts/04_generate_codebook.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows x `21` columns).
- **Output:** `documentation/codebook.md` with exact R types, missingness rates, empirical distributions, and derived variable formulas. 

## 2026-12-06 14:47:56 — Part 6.2 Exploratory Numerical Tables (`scripts/05_eda_tables.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows).
- **Output:** 12 numerical summary tables (`q01_outcome_ppw_distribution.csv` through `q12_missingness_sensitivity.csv`) saved in `output/tables/` with exact cell counts and `< 30` small-group flags. 
| 2026-12-06 | Part 6.4 | Build full pairwise correlation matrices (Pearson & Spearman), heatmap, and pre/post-cleaning comparison (`scripts/06_correlation_matrix.R`) | Computed 9x9 Pearson & Spearman matrices, saved `fig01_correlation_heatmap.png`, and quantified correlation shifts from raw CA residential records to the `1,870,496`-row clean dataset. | `scripts/06_correlation_matrix.R`, `output/tables/q13_*.csv`, `output/tables/q14_*.csv`, `output/figures/fig01_correlation_heatmap.png`, `documentation/prompt_log.md` | 
| 2026-12-06 | Run Part 4 script to compute raw file checksums, verify row counts, and complete data_provenance.md | Verified MD5 checksum (`3bedcb7b9cd2120c8656211906212055`), reconciled physical vs. parsed rows (3,995,665 parsed records), and populated all 8 provenance fields. | `scripts/01_collect_and_provenance.R`, `documentation/data_provenance.md`, `documentation/prompt_log.md` | 
| 2026-12-06 | Run Prompt 5.1 raw data audit script without modifying or saving data | Audited 3,995,665 raw rows (2,208,964 CA residential rows) across 94 columns and saved column profile plus problem examples to `documentation/data_audit.md`. | `scripts/02_audit_raw_data.R`, `documentation/data_audit.md`, `documentation/prompt_log.md` | 

## 2026-12-06 14:54:25 — Part 5.3 Data Cleaning Execution (`scripts/03_clean_data.R`)
- **Approved Rules Applied:** 1A, 2A, 3A, 4A, 5A, 6A, 7A (with 17 hardware brand/model columns pruned), and 8A.
- **Row Progression:** Raw US (`3,995,665`) -> CA (`2,257,722`) -> CA Res (`2,208,964`) -> 2010–2025 (`2,156,081`) -> Valid Price & Size (`1,930,299`) -> Size <= 100 kW & PPW $0.50–$25/W (`1,870,496`, 96.90% retention).
- **Outputs Written:** `data/processed/ca_res_solar_2010_2025_clean.rds`, `data/processed/ca_res_solar_2010_2025_clean.csv`, and `documentation/wrangling_log.md`. 

## 2026-12-06 14:54:47 — Part 5.4 Codebook Generation (`scripts/04_generate_codebook.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows x `21` columns).
- **Output:** `documentation/codebook.md` with exact R types, missingness rates, empirical distributions, and derived variable formulas. 

## 2026-12-06 14:54:57 — Part 6.2 Exploratory Numerical Tables (`scripts/05_eda_tables.R`)
- **Input:** `data/processed/ca_res_solar_2010_2025_clean.rds` (`1,870,496` rows).
- **Output:** 12 numerical summary tables (`q01_outcome_ppw_distribution.csv` through `q12_missingness_sensitivity.csv`) saved in `output/tables/` with exact cell counts and `< 30` small-group flags. 
| 2026-12-06 | Part 6.4 | Build full pairwise correlation matrices (Pearson & Spearman), heatmap, and pre/post-cleaning comparison (`scripts/06_correlation_matrix.R`) | Computed 9x9 Pearson & Spearman matrices, saved `fig01_correlation_heatmap.png`, and quantified correlation shifts from raw CA residential records to the `1,870,496`-row clean dataset. | `scripts/06_correlation_matrix.R`, `output/tables/q13_*.csv`, `output/tables/q14_*.csv`, `output/figures/fig01_correlation_heatmap.png`, `documentation/prompt_log.md` | 
| 2026-12-06 | Part 9.1-9.2 | Upgrade master script, rewrite README with verified script table, and record software versions | Verified clean-session runtime (281.3s, 49 artifacts), updated `README.md`, and saved `documentation/software_versions.txt` | `scripts/00_run_all.R`, `README.md`, `documentation/software_versions.txt`, `documentation/prompt_log.md` |
| 2026-12-06 | Part 9.3 | Fresh-copy test: clone the repository to a new folder, place the raw data per the README, run the master script, compare outputs | Fresh run completed in 323.2 seconds with no edits. All 17 tables match exactly (initial differences were Windows line endings only); PNG figures match; PDF figures differ only in embedded creation time; codebook, audit, and provenance differ only in generated timestamps; wrangling log gained one validation line and prompt log gained script-appended run rows, both by design. Interpretation in model_results.md reproduced from documentation/interpretation.md | `scripts/00_run_all.R`, `documentation/interpretation.md`, `scripts/08_models.R` |


| 2026-12-06 | Part 11.1 | Export the data the interactive page needs from the processed data and tables | scripts/09_export_page_data.R builds histogram bins by income band, a 2,000-row model sample (seed 314), calibration bands, and table views, writes them into the marked data block in docs/index.html, and verifies totals against q01 and q07 (1,870,496 rows; median 4.2534; low-income median 4.500) | `scripts/09_export_page_data.R`, `docs/index.html` |
| 2026-12-06 | Part 11.2-11.4 | Write the one-file interactive report and rebuild every figure in the page | docs/index.html is a single self-contained file (own CSS and JavaScript, no external loads): interactive correlation heat map, threshold explorer on the histogram, annual trend with year readout and toggles, static scale figure, income-ownership points with toggles, equity trajectory with play and year slider, OLS and residual scatters, calibration chart; Okabe-Ito colors match the static report | `docs/index.html` |

| 2026-12-07 | Part 10 | Dictate report interpretations section by section (figures, models, findings, limitations) | Interpretation text inserted into LaTeX sections; numbers taken from output tables only | `report/static/` |
| 2026-12-09 | Part 10 | Complete remaining interpretation, executive summary, and number audit | All figures and models discussed; audit against q07, q09, q11, m01, m02, m03 matched | `report/static/` |
| 2026-12-10 | Part 11 | Fix page labels and captions; verify all 10 charts | Equity legend matches two bands; caption reconciles 46.67% whole-period vs 39.44% in 2025; overlap check passed | `docs/index.html` |
| 2026-12-11 | Part 10 | Compile in Overleaf; audit compiled PDF against source tables | Three correlation values corrected to q13 source (-0.15, -0.16, 0.08); unsourced post-NEM 3.0 row removed; PDF committed as `report/buan314-370-project-archer.pdf` | `report/`, `report/static/sec04_exploratory_analysis.tex` |
| 2026-12-11 | Parts 10-11 | Remove cancelled presentation (Part 12) from title page and README; restore finalized page | Recording link removed (commits 4a10870, 13c0608); placeholder page replaced with finalized interpretations (commit e6388a5) | `report/static/sec00_title_and_exec.tex`, `README.md`, `docs/index.html` |