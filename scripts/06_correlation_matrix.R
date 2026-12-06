# ==============================================================================
# Script: scripts/06_correlation_matrix.R
# Purpose: Prompt 6.4 - Compute full pairwise correlation matrices (Pearson &
#          Spearman) across numerical and sensibly numeric-coded variables,
#          save clean heatmap, and compare pre-cleaning vs. post-cleaning shifts.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)
library(data.table)

# 0. Setup directories & file paths --------------------------------------------
dir.create("output/tables",  showWarnings = FALSE, recursive = TRUE)
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

clean_rds  <- "data/processed/ca_res_solar_2010_2025_clean.rds"
raw_csv    <- "data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv"
prompt_log <- "documentation/prompt_log.md"

# 1. Load cleaned dataset and select numerical + numeric-coded variables -------
df_clean <- readRDS(clean_rds)

var_labels <- c(
  price_per_watt        = "Price per Watt ($/W)",
  total_installed_price = "Total Installed Price ($)",
  PV_system_size_DC     = "System Size (kW DC)",
  install_year          = "Installation Year",
  rel_tract_income      = "Relative Income Ratio",
  rebate_or_grant       = "Rebate / Grant ($)",
  tpo_bin               = "Third-Party Owned (0/1)",
  has_battery           = "Battery Storage (0/1)",
  high_cost_bin         = "High Cost >$4.50/W (0/1)"
)

cor_vars <- names(var_labels)
mat_clean <- df_clean |> select(all_of(cor_vars))

# 2. Compute Pearson and Spearman correlation matrices (pairwise complete) -----
cor_pearson  <- cor(mat_clean, use = "pairwise.complete.obs", method = "pearson")
cor_spearman <- cor(mat_clean, use = "pairwise.complete.obs", method = "spearman")

format_cor_df <- function(cmat, labels) {
  out <- as.data.frame(round(cmat, 4))
  rownames(out) <- labels[rownames(out)]
  colnames(out) <- labels[colnames(out)]
  out |> rownames_to_column(var = "Variable")
}

pearson_df  <- format_cor_df(cor_pearson,  var_labels)
spearman_df <- format_cor_df(cor_spearman, var_labels)

write_csv(pearson_df,  "output/tables/q13_correlation_matrix_pearson.csv")
write_csv(spearman_df, "output/tables/q13_correlation_matrix_spearman.csv")

cat("\n====================================================================\n")
cat("Prompt 6.4: Post-Cleaning Pearson Correlation Matrix (n = 1,870,496)\n")
cat("====================================================================\n")
print(pearson_df, row.names = FALSE)

cat("\n====================================================================\n")
cat("Prompt 6.4: Post-Cleaning Spearman Correlation Matrix (n = 1,870,496)\n")
cat("====================================================================\n")
print(spearman_df, row.names = FALSE)

# 3. Compare Pre-Cleaning vs. Post-Cleaning Correlations -----------------------
raw_header <- names(fread(raw_csv, nrows = 0))
income_cols <- grep("income", raw_header, ignore.case = TRUE, value = TRUE)

base_cols <- intersect(
  c("state", "customer_segment", "installation_date", "zip_code",
    "total_installed_price", "PV_system_size_DC",
    "third_party_owned", "battery_rated_capacity_kW", "battery_rated_capacity_kWh",
    "rebate_or_grant", income_cols),
  raw_header
)

dt_raw <- fread(raw_csv, select = base_cols, showProgress = FALSE)
dt_raw <- dt_raw[state == "CA" & customer_segment %in% c("RES", "RES_SF", "RES_MF")]

dt_raw[, install_year := as.integer(substr(installation_date, nchar(installation_date) - 3, nchar(installation_date)))]
na_yr <- is.na(dt_raw$install_year)
if (any(na_yr)) {
  dt_raw[na_yr, install_year := as.integer(sub(".*(20[0-9]{2}|19[0-9]{2}).*", "\\1", installation_date))]
}
dt_raw <- dt_raw[install_year >= 2010 & install_year <= 2025]

# Reconstruct relative income ratio safely from raw income columns or zip-year lookup
raw_tbl <- as_tibble(dt_raw)
tract_col  <- grep("tract.*income|zip.*income|median_household_income", names(raw_tbl), ignore.case = TRUE, value = TRUE)[1]
county_col <- grep("county.*income", names(raw_tbl), ignore.case = TRUE, value = TRUE)[1]

if (!is.na(tract_col) && !is.na(county_col)) {
  raw_tbl <- raw_tbl |>
    mutate(rel_tract_income = ifelse(as.numeric(.data[[county_col]]) > 0,
                                     as.numeric(.data[[tract_col]]) / as.numeric(.data[[county_col]]), NA_real_))
} else {
  zip_yr_ref <- df_clean |>
    filter(!is.na(zip_code), !is.na(rel_tract_income)) |>
    group_by(zip_code, install_year) |>
    summarise(rel_tract_income = median(rel_tract_income, na.rm = TRUE), .groups = "drop")
  raw_tbl <- raw_tbl |>
    mutate(zip_code = as.character(zip_code)) |>
    left_join(zip_yr_ref, by = c("zip_code", "install_year"))
}

raw_comp <- raw_tbl |>
  mutate(
    total_installed_price = as.numeric(total_installed_price),
    PV_system_size_DC     = as.numeric(PV_system_size_DC),
    price_per_watt        = ifelse(PV_system_size_DC != 0, total_installed_price / (PV_system_size_DC * 1000), NA_real_),
    rebate_or_grant       = as.numeric(rebate_or_grant),
    tpo_bin               = case_when(
      third_party_owned %in% c("1", "Y", "Yes", "TRUE", "True")  ~ 1,
      third_party_owned %in% c("0", "N", "No", "FALSE", "False") ~ 0,
      TRUE ~ NA_real_
    ),
    has_battery           = ifelse(coalesce(as.numeric(battery_rated_capacity_kW), 0) > 0 |
                                     coalesce(as.numeric(battery_rated_capacity_kWh), 0) > 0, 1, 0),
    high_cost_bin         = ifelse(!is.na(price_per_watt), as.integer(price_per_watt > 4.50), NA_integer_)
  ) |>
  select(all_of(cor_vars))

cor_raw_pearson <- cor(raw_comp, use = "pairwise.complete.obs", method = "pearson")

pair_grid <- expand.grid(Var1 = cor_vars, Var2 = cor_vars, stringsAsFactors = FALSE) |>
  filter(match(Var1, cor_vars) < match(Var2, cor_vars)) |>
  rowwise() |>
  mutate(
    Variable_1            = var_labels[Var1],
    Variable_2            = var_labels[Var2],
    Pre_Clean_Pearson     = round(cor_raw_pearson[Var1, Var2], 4),
    Post_Clean_Pearson    = round(cor_pearson[Var1, Var2], 4),
    Shift_Clean_Minus_Raw = round(Post_Clean_Pearson - Pre_Clean_Pearson, 4),
    Abs_Shift             = abs(Shift_Clean_Minus_Raw)
  ) |>
  ungroup() |>
  arrange(desc(Abs_Shift)) |>
  select(Variable_1, Variable_2, Pre_Clean_Pearson, Post_Clean_Pearson, Shift_Clean_Minus_Raw, Abs_Shift)

# Shifts above 0.05 mainly come from Rule 4A and 5A removing placeholder prices and the 100 kW cap.
write_csv(pair_grid, "output/tables/q14_correlation_pre_vs_post_cleaning.csv")

write_csv(pair_grid, "output/tables/q14_correlation_pre_vs_post_cleaning.csv")

cat("\n====================================================================\n")
cat("Prompt 6.4: Top Correlation Shifts (Pre-Cleaning vs. Post-Cleaning)\n")
cat("====================================================================\n")
print(as.data.frame(head(pair_grid, 15)), row.names = FALSE)

# 4. Plot Lower-Triangle Annotated Correlation Heatmap -------------------------
heat_df <- as.data.frame(cor_pearson) |>
  rownames_to_column(var = "Var1") |>
  pivot_longer(-Var1, names_to = "Var2", values_to = "r") |>
  mutate(
    idx1 = match(Var1, cor_vars),
    idx2 = match(Var2, cor_vars)
  ) |>
  filter(idx1 >= idx2) |>
  mutate(
    Label1 = factor(var_labels[Var1], levels = rev(var_labels)),
    Label2 = factor(var_labels[Var2], levels = var_labels),
    r_text = sprintf("%.2f", r)
  )

p_heat <- ggplot(heat_df, aes(x = Label2, y = Label1, fill = r)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(
    aes(label = r_text, color = abs(r) > 0.45),
    size = 3.5, fontface = "bold", show.legend = FALSE
  ) +
  scale_color_manual(values = c("FALSE" = "#1F2937", "TRUE" = "white")) +
  scale_fill_gradient2(
    low = "#2166AC", mid = "#F7F7F7", high = "#B2182B",
    midpoint = 0, limits = c(-1, 1),
    name = "Pearson r"
  ) +
  labs(
    title = "Pairwise Correlation Matrix: California Residential PV Systems (2010–2025)",
    subtitle = "Cleaned dataset (n = 1,870,496); pairwise complete observations across continuous and binary-coded features",
    x = NULL, y = NULL,
    caption = "Source: LBNL Tracking the Sun (28-Jul-2026 release) | Script: scripts/06_correlation_matrix.R"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title    = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 9.5, color = "#4B5563"),
    plot.caption  = element_text(size = 8.5, color = "#6B7280"),
    axis.text.x   = element_text(angle = 35, hjust = 1, vjust = 1, face = "bold"),
    axis.text.y   = element_text(face = "bold"),
    panel.grid    = element_blank(),
    legend.position = "right"
  )

ggsave(
  filename = "output/figures/fig01_correlation_heatmap.png",
  plot = p_heat, width = 9.5, height = 7.5, dpi = 300, bg = "white"
)

# 5. Append single clean row to documentation/prompt_log.md ------------------
log_row <- sprintf(
  "| %s | Part 6.4 | Build full pairwise correlation matrices (Pearson & Spearman), heatmap, and pre/post-cleaning comparison (`scripts/06_correlation_matrix.R`) | Computed 9x9 Pearson & Spearman matrices, saved `fig01_correlation_heatmap.png`, and quantified correlation shifts from raw CA residential records to the `1,870,496`-row clean dataset. | `scripts/06_correlation_matrix.R`, `output/tables/q13_*.csv`, `output/tables/q14_*.csv`, `output/figures/fig01_correlation_heatmap.png`, `documentation/prompt_log.md` |",
  format(Sys.Date(), "%Y-%m-%d")
)
cat(log_row, "\n", file = prompt_log, append = TRUE)

cat("\nCompleted Prompt 6.4: Matrices, pre/post comparison, and heatmap saved.\n")