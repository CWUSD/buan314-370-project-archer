# Postmortem Evidence Tally (Prompt 13.1)

- **Project:** California Residential Solar PV Installed Prices (2010–2025) (`CWUSD/buan314-370-project-archer`)
- **Sources Audited:** `documentation/prompt_log.md`, `documentation/wrangling_log.md`, `report/static/app_c_ai_statement.tex`, and Git commit history through `2026-12-11`
- **Note:** Reported strictly from project records without self-rating or commentary.

| Task | Logged Prompts / Entries | Re-asks or Corrections | First-Try Checkpoint Failures | Caught Errors & Quoted Log Entries (with Date) | Sent Back to Earlier Part |
| :--- | :---: | :---: | :---: | :--- | :---: |
| 1. Brainstorming research questions | 1 (plus Appendix C) | 1 (topic pivot) | 1 (data-center topic dropped) | `2026-11-30` & Appendix C: Initial data-center construction topic abandoned after public-data checks showed insufficient open records; residential solar PV selected. | Yes (pivoted before Part 1) |
| 2. Refining the problem statements | 2 | 1 | 0 | `2026-11-30`: `"Locked financing manager scope, >$4.50/W high-cost threshold, and census tract income strata."` Re-unified on `2026-12-06`. | Yes (`2026-12-06` re-check) |
| 3. Searching for data | 1 | 0 | 0 | `2026-11-30`: `"11/11 Pass, GO decision recorded; driver correlations verified in Part 6.4"` | No |
| 4. Checking data viability | 2 | 0 | 0 | `2026-11-30` & `2026-12-06`: `"Reconciled 3,996,415 physical lines minus 750 embedded newlines = 3,995,665 records"`; audited 94 columns in `documentation/data_audit.md`. | No |
| 5. Collecting data and recording provenance | 2 | 0 | 0 | `2026-12-06`: `"Verified MD5 checksum (3bedcb7b9cd2120c8656211906212055), reconciled physical vs. parsed rows (3,995,665 parsed records), and populated all 8 provenance fields."` | No |
| 6. Cleaning and preprocessing | 3 | 1 | 1 (validation expanded 8 to 10 checks) | `2026-12-06`: `"Fix zip/battery/date/NA-column issues, add cleaning plan, and run automated assertions"` (later passed 10/10 checks on `1,870,496` rows). | Yes (`2026-12-06` Part 5 fixes) |
| 7. Building the codebook | 2 | 0 | 0 | `2026-12-06`: `"codebook.md with exact R types, missingness rates, empirical distributions, and derived variable formulas"` (`1,870,496` rows x `21` columns). | No |
| 8. Exploratory analysis | 4 | 1 | 0 | `2026-12-05`: `"Evaluated 3 alternative explanations (time/battery mix, TPO appraised value, panel upgrades) and removed causal wording"` on Q7 income-gap interpretation. | No |
| 9. Prototyping the visualizations | 3 | 1 | 1 (`fig06` denominator mismatch) | `2026-12-06`: `"fig06 shares recomputed on the all-installations denominator to match the q11 table"` | Yes (`2026-12-06` Part 7 fix) |
| 10. The interactive HTML report | 3 | 1 | 1 (stale placeholder pushed) | `2026-12-10`: `"Equity legend matches two bands; caption reconciles 46.67% whole-period vs 39.44% in 2025"`; `2026-12-11`: `"placeholder page replaced with finalized interpretations (commit e6388a5)"`. | Yes (`2026-12-10` & `2026-12-11`) |
| 11. Regression models | 5 | 1 | 1 (Part 8.5 wording errors) | `2026-12-06`: `"Corrected four sentences that wrongly conditioned income and era effects on battery status"` | No |
| 12. Version control and GitHub | 3 | 2 | 1 (stale HTML committed) | `2026-12-11`: `"Recording link removed (commits 4a10870, 13c0608); placeholder page replaced with finalized interpretations (commit e6388a5)"`. | Yes (`2026-12-11`) |
| 13. The replication package | 3 | 1 | 1 (master script coverage) | `2026-12-06`: `"00_run_all.R now runs provenance, audit, codebook, validation, EDA, correlation, and charts"` and `"Fresh run completed in 323.2 seconds with no edits. All 17 tables match exactly."` | Yes (`2026-12-06` Part 3 fix) |
| 14. The static report in LaTeX | 6 | 3 (layout + number audit) | 2 (title-page overflow/spacing + wrong correlations in first PDF) | `2026-12-11`: `"Three correlation values corrected to q13 source (-0.15, -0.16, 0.08); unsourced post-NEM 3.0 row removed"`; title-page URL overflow, vertical gap, and research-paper layout revised across LaTeX iterations. | No |
| 15. Preparing the presentation | 1 (cancellation update) | 0 | No record (cancelled) | `2026-12-11`: `"Remove cancelled presentation (Part 12) from title page and README"` (commits `4a10870`, `13c0608`). | No |


