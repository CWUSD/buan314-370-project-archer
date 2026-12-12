# California Residential Solar PV Installed Prices (2010-2025)

**Author:** Cecilia Archer  
**Course:** BUAN 314-370 (Business Analytics Project)  
**Repository:** `https://github.com/CWUSD/buan314-370-project-archer`
**AI Collaboration Postmortem:** [`documentation/postmortem.md`](documentation/postmortem.md) ([Evidence Tally](documentation/postmortem_evidence.md))
---

## 1. Business Problem Statements

- **Descriptive:** A residential solar financing program manager needs to see how installed price per watt ($/W DC) and installed capacity changed across California residential PV systems from 2010 to 2025, compared across ownership model (host-owned vs. third-party owned), battery storage pairing, and census tract relative income group (tract median household income relative to county median in the installation year: below 80%, 80% to 100%, 100% to 120%, and above 120%), to set realistic financing caps and consumer price benchmarks.
- **Predictive:** At the moment a homeowner submits a solar installation application, before final construction cost is known, the program manager wants two estimates for each California residential PV installation from planned system size (kW DC), ownership model, battery storage inclusion, installation year, and census tract income characteristics: (1) regression, the expected installed price per watt ($/W DC); (2) classification, whether the installation will be a high-cost system, defined as price per watt above $4.50/W (yes or no), so overpriced quotes can be flagged for pre-approval review.
- **Prescriptive:** Given those predictions, how should the program manager allocate a fixed annual financing and subsidy budget across residential installations to maximize total supported capacity (kW DC), subject to keeping the share of funded installations above $4.50/W below 15% and keeping the share of funded installations in low-income census tracts (below 80% of county median income) at or above their current 12.81% share of installations?

---

## 2. Project Deliverables & Links

- **Research Proposal (Milestone 1):** [`documentation/proposal.md`](documentation/proposal.md)
- **Static Report (Overleaf LaTeX & Compiled PDF):** [`report/static/`](report/static/) *(Overleaf source and compiled PDF)*
- **Interactive Report (GitHub Pages):** `https://cwusd.github.io/buan314-370-project-archer/` *(source in [`docs/index.html`](docs/index.html))*

---

## 3. Data Source, License & Access

- **Dataset:** Lawrence Berkeley National Laboratory (LBNL) *Tracking the Sun* public dataset (28-Jul-2026 release, `TTS_LBNL_public_file_28-Jul-2026_all.csv`, 3,995,665 raw records across U.S. states; 1,870,496 cleaned California residential PV records from 2010-2025).
- **License:** Public U.S. Department of Energy / LBNL research dataset permitting academic and non-commercial analytical use with attribution.
- **How to Obtain:** Download `TTS_LBNL_public_file_28-Jul-2026_all.csv` directly from `https://emp.lbl.gov/tracking-the-sun` (complete the short public user registration form; no fee) and save it to `data/raw/`. The raw CSV (> 50 MB) is excluded from Git tracking via `.gitignore`; full provenance and MD5 verification details are recorded in [`documentation/data_provenance.md`](documentation/data_provenance.md).

---

## 4. Software & Package Versions

- **R Version:** `R version 4.6.1 (2026-06-24 ucrt)`
- **IDE:** RStudio (Desktop)
- **Required R Packages:** `data.table` (1.18.6.1), `ggplot2` (4.0.3), `lubridate` (1.9.5), `scales` (1.4.0), `tidyverse` (2.0.0)
- **Full Version Record:** [`documentation/software_versions.txt`](documentation/software_versions.txt)

---

## 5. How to Reproduce Everything (4 Steps)

1. Clone this repository (`git clone https://github.com/CWUSD/buan314-370-project-archer.git`) and open the project folder in RStudio.
2. Download `TTS_LBNL_public_file_28-Jul-2026_all.csv` from `https://emp.lbl.gov/tracking-the-sun` into `data/raw/`.
3. Install the required R packages by running `install.packages(c("data.table", "ggplot2", "lubridate", "scales", "tidyverse"))` in the RStudio Console.
4. Restart R (`Session` -> `Restart R`) and run `source("scripts/00_run_all.R")` to execute all numbered scripts in order.

**Expected Run Time:** ~5.4 minutes (323.2 seconds verified in the fresh-copy test).

---

## 6. Folder Map

```text
buan314-370-project-archer/
|-- README.md                     # Project overview, 5-step reproduction guide, and script table
|-- CLAUDE.md                     # Project conventions and AI assistant guardrails
|-- data/
|   |-- raw/                      # Raw LBNL Tracking the Sun CSV (excluded from Git via .gitignore)
|   `-- processed/                # Cleaned CA residential dataset (.rds and .csv)
|-- documentation/                # Proposal, provenance, audit, wrangling log, codebook, model results, software versions
|-- scripts/                      # Numbered R scripts (01-09), theme helper, and master script (00_run_all.R)
|-- output/
|   |-- tables/                   # Descriptive summary tables (q01-q14) and regression/LPM tables (m01-m03)
|   |-- figures/                  # Publication-grade PNG/PDF figures (fig00, fig02-fig09)
|   `-- palette.json              # Exported Okabe-Ito color palette for interactive HTML report
|-- report/static/                # Overleaf LaTeX source and compiled static PDF report
`-- docs/index.html               # Hand-crafted interactive HTML report (GitHub Pages)
```

---

## 7. Script Table (Verified from `scripts/`)

| Order | Script | Purpose | Reads | Writes | Packages |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 0 | `scripts/00_run_all.R` | Master pipeline running scripts `01` through `09` in isolated clean environments with timing and artifact verification | `scripts/01` through `scripts/09` | Console timing report and full artifact verification | Base R |
| setup | `scripts/00_setup_workspace.R` | One-time workspace scaffolding: creates folders and starter documents. Not part of reproduction | None | `.gitignore`, `CLAUDE.md`, documentation templates | Base R |
| 1 | `scripts/01_collect_and_provenance.R` | Verify raw file integrity, record line/record counts and MD5 checksum | `data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv` | `documentation/data_provenance.md` | `tidyverse` |
| 2 | `scripts/02_audit_raw_data.R` | Read-only quality audit of raw dataset prior to filtering or cleaning | `data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv` | `documentation/data_audit.md` | `tidyverse`, `lubridate` |
| 3 | `scripts/03_clean_data.R` | Apply approved filtering and cleaning rules (1A-8A) to isolate 2010-2025 CA residential PV systems | `data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv` | `data/processed/ca_res_solar_2010_2025_clean.rds`, `.csv`, `documentation/wrangling_log.md` | `tidyverse` |
| 4 | `scripts/04_generate_codebook.R` | Auto-generate variable definitions, types, missing rates, and summary statistics | `data/processed/ca_res_solar_2010_2025_clean.rds` | `documentation/codebook.md` | `tidyverse` |
| 5 | `scripts/04_validate_clean_data.R` | Run automated integrity assertions on row counts, date bounds, and missingness | `data/processed/ca_res_solar_2010_2025_clean.rds` | Console assertion verification | `tidyverse` |
| 6 | `scripts/05_eda_tables.R` | Compute exact numerical summary tables answering exploration sub-questions Q1-Q12 | `data/processed/ca_res_solar_2010_2025_clean.rds` | `output/tables/q01_*.csv` through `q12_*.csv` | `tidyverse` |
| 7 | `scripts/06_correlation_matrix.R` | Compute Pearson/Spearman correlation matrices and pre- vs. post-cleaning correlation shifts | `data/processed/ca_res_solar_2010_2025_clean.rds`, raw CSV | `output/tables/q13_*.csv`, `q14_*.csv`, correlation figure | `tidyverse`, `data.table` |
| Helper | `scripts/07_theme_and_palette.R` | Define Okabe-Ito colorblind-safe palette, `theme_solar()`, and 300-dpi figure export helper | None (sourced by `07` and `08`) | `output/palette.json`, `output/figures/fig00_palette_sample.png` | `ggplot2`, `scales` |
| 8 | `scripts/07_eda_charts.R` | Generate publication-grade EDA story figures (`fig02` through `fig06`) | `data/processed/ca_res_solar_2010_2025_clean.rds`, `scripts/07_theme_and_palette.R` | `output/figures/fig02_*.png` through `fig06_*.png` (and `.pdf`) | `tidyverse`, `scales` |
| 9 | `scripts/08_models.R` | Fit OLS (`price_per_watt`) and LPM (`high_cost_bin`) models, compute diagnostics, scenario predictions, and model report | `data/processed/ca_res_solar_2010_2025_clean.rds`, `scripts/07_theme_and_palette.R` | `output/tables/m01-m03.csv`, `output/figures/fig07-fig09.png`, `documentation/model_results.md` | `tidyverse` |
| 10 | `scripts/09_export_page_data.R` | Export the data the interactive page needs (histogram bins, model sample, calibration bands, table views) into the marked data block in `docs/index.html` and verify totals against q01 and q07 | `data/processed/ca_res_solar_2010_2025_clean.rds`, `output/tables/` | `docs/index.html` data block | `tidyverse` |

---

## 8. AI-Use Statement

AI coding and writing assistants (Claude / Gemini) were used during this project to structure R scripts, troubleshoot syntax and visualization layouts, format Markdown/LaTeX tables, and check statistical wording against course rubrics. All problem statements, data cleaning rules, predictor selections, analytical interpretations, and business conclusions were reviewed, verified against raw outputs, and authored by Cecilia Archer. A chronological log of prompts and verification steps is maintained in [`documentation/prompt_log.md`](documentation/prompt_log.md).
