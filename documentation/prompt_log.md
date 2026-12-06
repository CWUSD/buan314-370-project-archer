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
| 2026-12-06 | Part 5.2 & 5.5 | Fix zip/battery/date/NA-column issues, add cleaning plan, and run automated assertions | Passed 8/8 automated validation checks on 1,870,496 rows (`04_validate_clean_data.R`) | `scripts/03_clean_data.R`, `scripts/04_validate_clean_data.R`, `documentation/cleaning_plan.md`, `documentation/codebook.md` |