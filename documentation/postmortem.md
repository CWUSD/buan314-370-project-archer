# AI Collaboration Postmortem

**Author:** Cecilia Archer  
**Course:** BUAN 314-370: Business Analytics Project  
**Repository:** `CWUSD/buan314-370-project-archer`

Ratings use the three levels specified in the assignment: **Strong partner**, **Useful with supervision**, or **Left more to be desired**. Objective log counts and quotations are tallied in `documentation/postmortem_evidence.md`.

## 1. Task Assessment Table

| Task | Rating | Evidence | What I Had to Supply or Catch |
| :--- | :--- | :--- | :--- |
| Brainstorming research questions | Strong partner | `2026-11-30` & Appendix C: An initial data-center construction topic was explored first and abandoned after public-data checks found insufficient open records; residential solar PV was then selected as a feasible, public-data-rich domain. | I designed the screening funnel: I asked from different angles, had the assistant rank available public resources each time, and iterated until one topic satisfied both data depth and BUAN 381 continuity. |
| Refining the problem statements | Useful with supervision | `2026-11-30` log: `"Locked financing manager scope, >$4.50/W high-cost threshold, and census tract income strata."` The three statements were re-unified on `2026-12-06`. | Because the data could not support my initial decision framing, I reshaped the statements around what the data actually measure: a residential financing program manager, a self-defined `$4.50/W` quote threshold, and a `12.81%` low-income tract floor. |
| Searching for data | Strong partner | `2026-11-30` log: 11-item data feasibility scorecard, `"11/11 Pass, GO decision recorded."` | I imposed the constraint that candidate sources had to be cleanable within my technical scope rather than merely large on paper. |
| Checking data viability | Useful with supervision | `2026-11-30` & `2026-12-06` log: raw audit of `3,995,665` rows across 94 columns; row reconciliation `"3,996,415 physical lines minus 750 embedded newlines = 3,995,665 records"`. | I verified that the dataset could answer all three analytical questions before committing to it, instead of accepting the scorecard summary at face value. |
| Collecting data and recording provenance | Strong partner | `2026-12-06` log: MD5 checksum `3bedcb7b9cd2120c8656211906212055` verified and all 8 provenance fields populated in `documentation/data_provenance.md`. | I manually downloaded the LBNL file and verified the provenance fields and MD5 checksum item by item. |
| Cleaning and preprocessing | Useful with supervision | `2026-12-01` log: `3,995,665` rows cleaned to `1,870,496`. `2026-12-06` log: `"Fix zip/battery/date/NA-column issues"` and validation expanded from 8 checks to 10 before passing `10/10`. | Every cleaning decision (Rules 1A–8A)—what rows to drop, what capacity and unit-price bounds to enforce, and what predictors to derive—required my explicit approval. |
| Building the codebook | Strong partner | `2026-12-06` log: codebook generated from the cleaned data (`1,870,496` rows x `21` columns) with R types, missingness rates, and derived-variable formulas. | I determined which 21 variables to retain and verified every definition against the LBNL user guide. |
| Exploratory analysis | Strong partner | `2026-12-05` log: Q1–Q12 tables generated; Q4 (`3.613`) and Q5 (`4.710`) matched exactly in Excel Power Query. Same day, the Q7 income-gap interpretation was challenged and causal wording removed. | I cross-checked two key tables independently in Excel Power Query and refused causal language on the low-income pricing gap until alternative explanations were evaluated. |
| Prototyping the visualizations | Useful with supervision | `2026-12-06` log: six prototype figures plus the correlation heat map; `fig06` shares were recomputed on the all-installations denominator to match table `q11`. | I directed the visual layout, typography, and denominator consistency across charts so every figure matched its underlying summary table. |
| The interactive HTML report | Strong partner | `2026-12-06` log: single self-contained `docs/index.html` rebuilding all charts and verifying totals against `q01` and `q07`. On `2026-12-11`, a stale placeholder copy in GitHub was replaced with the finalized page (commits `e6388a5`, `4a10870`). | I specified the interactive controls and caught that an earlier placeholder HTML file had been pushed to the repository. |
| Regression models | Strong partner | `2026-12-06` log: OLS and LPM fitted on `1,726,144` complete rows; Part 8.5 `"Corrected four sentences that wrongly conditioned income and era effects on battery status"`; scenario 1 verified by hand. | I locked the predictor set prior to fitting, excluded `total_installed_price` to prevent target leakage, and hand-checked the first scenario prediction (`$4.60/W`) from the fitted equation. |
| Version control and GitHub | Left more to be desired | `2026-12-11` log: an older placeholder version of the interactive HTML page was committed and pushed, and cancelled Part 12 presentation links remained in `README.md` and the title page until fixed across commits `5fb2851`, `e6388a5`, `4a10870`, and `13c0608`. | Keeping synchronized versions across local folders, Overleaf, and GitHub required manual repository audits on the final day to ensure final deliverables replaced earlier drafts. |
| The replication package | Strong partner | `2026-12-06` log: `"Fresh run completed in 323.2 seconds with no edits. All 17 tables match exactly."` | I executed the fresh-clone replication test myself following `README.md` and compared all generated tables and figures against the originals. |
| The static report in LaTeX | Useful with supervision | `2026-12-11` log: Overleaf compilation and audit caught title-page URL overflow, excessive vertical spacing, three wrong correlation values in Table 6 (`-0.18`, `-0.21`, `0.12` corrected to `q13` values `-0.15`, `-0.16`, `0.08`), and one unsourced post-NEM 3.0 row. | I dictated the report interpretations section by section, required standard U.S. university research-paper formatting on the title/abstract page, and audited every compiled number against the CSV source tables. |
| Preparing the presentation | Cancelled | `2026-12-11` log: Part 12 (recorded presentation) was cancelled by the instructor; recording links were removed from the title page and `README.md` (commits `4a10870`, `13c0608`). | Nothing to supply; the task did not take place. |

## 2. Six Short Answers

**1. Where was the assistant the strongest partner, and what about that task made it so?**

Brainstorming research questions and searching for public data were where the assistant worked best. Early in the project, speed across many candidate topics matters most: I tested a data-center environmental and economic topic first, saw that open records were too sparse, and pivoted to residential solar PV. My contribution was the selection funnel—asking from different angles, having the assistant rank existing public datasets after each round, and narrowing to a source that could also carry into BUAN 381. Rapid retrieval on the assistant's side combined with clear ranking criteria on mine made that stage highly productive.

**2. Where did it leave the most to be desired, and what did that cost you?**

Version control and final packaging left the most to be desired. On the final day, an older placeholder version of `docs/index.html` was pushed to GitHub, and the first Overleaf LaTeX build had title-page URL overflow, awkward vertical spacing, three wrong correlation numbers in Table 6, and one row with no source table. None of those mistakes came from the underlying R scripts; all of them happened when drafts and numbers were assembled into final deliverables. The cost was an intensive final-day audit pass and multiple corrective commits (`5fb2851`, `e6388a5`, `4a10870`, `13c0608`).

**3. Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.**

One mistake I caught immediately was in Part 8.5, where four draft interpretation sentences wrongly conditioned income and post-NEM 3.0 effects on battery status; checking each sentence word-for-word against the regression specifications caught the error and restored proper *ceteris paribus* phrasing. One mistake I nearly missed was in Table 6 of the compiled LaTeX report: the correlation values `-0.18`, `-0.21`, and `0.12` looked plausible and matched the directional narrative, so they survived the first compile. Only auditing the compiled PDF directly against `q13` showed they should be `-0.15`, `-0.16`, and `0.08`.

**4. Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?**

Early in the project, my prompts were open-ended: explore a topic, find public energy datasets, and rank the options. That left the structure and verification criteria up to the assistant. Late in the project, my prompts embedded strict verification constraints: audit every number in the compiled report against the source CSV tables, change nothing that already matches, and list every discrepancy with its source file. What changed is that I stopped asking only for outputs and started requiring the exact proof check alongside the output.

**5. Which part of this project could you now do without an assistant? Which part could you not?**

I could now execute the data cleaning pipeline, validation assertions, and exploratory summary tables on my own: designing Rules 1A–8A, checking row reconciliations, and cross-verifying quantiles in Excel Power Query are methods I understand completely. By contrast, I could not yet build the self-contained interactive HTML report (`docs/index.html`) with ten custom JavaScript/SVG charts or troubleshoot complex LaTeX layout and table-width packages from scratch without an assistant's coding support.

**6. In three sentences, what would you tell a student starting this project next term?**

Use the AI assistant for coding and search speed, but keep every analytical decision—your topic funnel, cleaning bounds, and predictor set—strictly in your own hands. Always verify numbers against raw output CSVs rather than trusting prose that sounds logical, because plausible-looking errors easily survive first drafts and PDF compiles. Finally, inspect the live files in your GitHub repository at the very end, since packaging and version-control slips are where late errors hide[cite: 36, 37].
