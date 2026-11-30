# Project rules
- Language: R for all data work, analysis, models and figures. Do not switch languages.
- Never change, rename or delete anything in `data/raw/`.
- Every change to the data happens in a numbered script in `scripts/`.
- Log every data change in `documentation/wrangling_log.md`, every variable in `documentation/codebook.md`, and every prompt in `documentation/prompt_log.md`.
- Models are ordinary linear regressions only (including linear probability model for binary targets), fitted on all rows of processed data.
- Never commit files > 50 MB, passwords, API keys, or personal information to GitHub.
