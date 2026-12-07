# ==============================================================================
# Script: scripts/09_export_page_data.R
# Purpose: Prompt 11.1. Build every data view the interactive report page
#          (docs/index.html) needs, from the processed data and the summary
#          tables, and write them into the marked data block inside the page.
#          Rerunning the master script rebuilds the page data.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================
library(tidyverse)

clean_rds <- "data/processed/ca_res_solar_2010_2025_clean.rds"
df <- readRDS(clean_rds)

df <- df |>
  mutate(
    income_band = case_when(
      is.na(rel_tract_income) ~ "Missing Income",
      rel_tract_income < 0.80 ~ "< 80% (Low Income)",
      rel_tract_income < 1.00 ~ "80% to 100%",
      rel_tract_income <= 1.20 ~ "100% to 120%",
      TRUE ~ "> 120% (High Income)"
    ),
    income_band = factor(income_band, levels = c(
      "< 80% (Low Income)", "80% to 100%", "100% to 120%",
      "> 120% (High Income)", "Missing Income")),
    post_nem3 = as.integer(install_year >= 2023)
  )

bands <- c("< 80% (Low Income)", "80% to 100%", "100% to 120%", "> 120% (High Income)")

# --- Histogram bins ($0.10 bins, $0.50 to $25.00) per band plus all bands -----
# Loss recorded in wrangling log: within-bin detail below $0.10 is not shown;
# shares above any threshold move by at most 0.1 percentage points.
bin_edges <- seq(0.5, 25.0, by = 0.1)
hist_counts <- function(x) {
  h <- hist(x, breaks = bin_edges, plot = FALSE, right = FALSE, include.lowest = TRUE)
  h$counts
}
hist_all <- hist_counts(df$price_per_watt)
hist_band <- lapply(bands, function(b) hist_counts(df$price_per_watt[df$income_band == b]))
band_median <- sapply(bands, function(b) median(df$price_per_watt[df$income_band == b], na.rm = TRUE))
band_n <- sapply(bands, function(b) sum(df$income_band == b, na.rm = TRUE))

# --- Model samples (refit exactly as scripts/08_models.R) ---------------------
model_df <- df |>
  filter(!is.na(tpo_bin), !is.na(rel_tract_income)) |>
  mutate(income_band = droplevels(factor(income_band,
    levels = c("> 120% (High Income)", "< 80% (Low Income)", "80% to 100%", "100% to 120%"))))
fmla_ols <- price_per_watt ~ PV_system_size_DC + has_battery + tpo_bin + income_band + post_nem3
fmla_lpm <- high_cost_bin ~ PV_system_size_DC + has_battery + tpo_bin + income_band + post_nem3
ols <- lm(fmla_ols, data = model_df)
lpm <- lm(fmla_lpm, data = model_df)
model_df$ols_fitted <- fitted(ols)
model_df$ols_resid <- residuals(ols)
model_df$lpm_fitted <- fitted(lpm)

set.seed(314)
samp <- model_df[sample(nrow(model_df), 2000), ]
ols_sample <- cbind(round(samp$ols_fitted, 3), round(samp$price_per_watt, 3))
resid_sample <- cbind(round(samp$ols_fitted, 3), round(samp$ols_resid, 3))

calib <- model_df |>
  mutate(prob_band = cut(lpm_fitted, breaks = seq(0, 1, by = 0.1), include.lowest = TRUE)) |>
  group_by(prob_band) |>
  summarise(mean_pred = mean(lpm_fitted), actual_share = mean(high_cost_bin), n = n(), .groups = "drop")

# --- Table views ---------------------------------------------------------------
annual <- read_csv("output/tables/q03_annual_trends_2010_2025.csv", show_col_types = FALSE)
size_brackets <- read_csv("output/tables/q04_size_vs_ppw.csv", show_col_types = FALSE)
battery <- read_csv("output/tables/q06_battery_vs_ppw.csv", show_col_types = FALSE)
income_own <- read_csv("output/tables/q09_income_x_ownership_ppw.csv", show_col_types = FALSE)
equity <- read_csv("output/tables/q11_low_vs_high_income_over_time.csv", show_col_types = FALSE)
corr <- read_csv("output/tables/q13_correlation_matrix_pearson.csv", show_col_types = FALSE)

# --- JSON assembly (manual, no extra package) ----------------------------------
num <- function(x) ifelse(is.na(x), "null", format(x, scientific = FALSE, trim = TRUE))
arr <- function(v) paste0("[", paste(v, collapse = ","), "]")
obj <- function(...) {
  parts <- list(...)
  paste0("{", paste(sprintf('"%s":%s', names(parts), unlist(parts)), collapse = ","), "}")
}
str <- function(x) sprintf('"%s"', gsub('"', '\\\\"', x))

annual_json <- arr(sapply(seq_len(nrow(annual)), function(i) obj(
  year = num(annual$Installation_Year[i]), n = num(annual$Total_Installations_N[i]),
  median = num(annual$Median_Price_per_Watt_USD_W[i]), iqr = num(annual$IQR_Price_per_Watt_USD_W[i]),
  tpoShare = num(annual$TPO_Share_Valid_Pct[i]), batteryShare = num(annual$Battery_Share_Pct[i]))))
size_json <- arr(sapply(seq_len(nrow(size_brackets)), function(i) obj(
  bracket = str(size_brackets$System_Size_Bracket_kW_DC[i]), n = num(size_brackets$Total_Installations_N[i]),
  medianSize = num(size_brackets$Median_Size_kW_DC[i]), median = num(size_brackets$Median_Price_per_Watt_USD_W[i]),
  iqr = num(size_brackets$IQR_Price_per_Watt_USD_W[i]))))
battery_json <- arr(sapply(seq_len(nrow(battery)), function(i) obj(
  status = str(battery$Battery_Storage_Status[i]), n = num(battery$Total_Installations_N[i]),
  median = num(battery$Median_Price_per_Watt_USD_W[i]), iqr = num(battery$IQR_Price_per_Watt_USD_W[i]),
  highCostPct = num(battery$`High_Cost_Over_4.50_Pct`[i]))))
io_json <- arr(sapply(seq_len(nrow(income_own)), function(i) obj(
  band = str(income_own$Household_Income_Group[i]), ownership = str(income_own$Ownership_Status[i]),
  n = num(income_own$Total_Installations_N[i]), median = num(income_own$Median_Price_per_Watt_USD_W[i]),
  iqr = num(income_own$IQR_Price_per_Watt_USD_W[i]), highCostPct = num(income_own$`High_Cost_Over_4.50_Pct`[i]))))
eq_json <- arr(sapply(seq_len(nrow(equity)), function(i) obj(
  year = num(equity$Installation_Year[i]), band = str(equity$Household_Income_Group[i]),
  n = num(equity$Total_Installations_N[i]), share = num(equity$Share_of_Annual_CA_Pct[i]),
  batteryShare = num(equity$Battery_Share_Pct[i]), median = num(equity$Median_Price_per_Watt[i]))))
corr_labels <- corr$Variable
corr_matrix <- arr(sapply(seq_len(nrow(corr)), function(i)
  arr(num(as.numeric(corr[i, corr_labels])))))
corr_json <- obj(labels = arr(str(corr_labels)), matrix = corr_matrix)

# Exact shares above each slider threshold, computed from raw rows so the
# explorer matches the tables exactly (bin counting overstates the share at
# $4.50/W because many installations sit exactly on the boundary).
ths <- seq(3.5, 6.0, by = 0.05)
share_exact <- function(x) round(100 * sapply(ths, function(t) mean(x > t)), 4)
shares_all <- share_exact(df$price_per_watt)
shares_band <- lapply(bands, function(b) share_exact(df$price_per_watt[df$income_band == b]))

hist_json <- obj(
  binMin = "0.5", binWidth = "0.1",
  all = obj(counts = arr(hist_all), median = num(median(df$price_per_watt)), n = num(nrow(df)), shares = arr(num(shares_all))),
  bands = obj(
    `"< 80% (Low Income)"` = obj(counts = arr(hist_band[[1]]), median = num(band_median[1]), n = num(band_n[1]), shares = arr(num(shares_band[[1]]))),
    `"80% to 100%"` = obj(counts = arr(hist_band[[2]]), median = num(band_median[2]), n = num(band_n[2]), shares = arr(num(shares_band[[2]]))),
    `"100% to 120%"` = obj(counts = arr(hist_band[[3]]), median = num(band_median[3]), n = num(band_n[3]), shares = arr(num(shares_band[[3]]))),
    `"> 120% (High Income)"` = obj(counts = arr(hist_band[[4]]), median = num(band_median[4]), n = num(band_n[4]), shares = arr(num(shares_band[[4]])))
  ))
# obj() quotes keys; strip the extra quotes around band keys
hist_json <- gsub('""', '"', hist_json)

pairs <- function(m) arr(apply(m, 1, function(r) arr(num(r))))
calib_json <- arr(sapply(seq_len(nrow(calib)), function(i) obj(
  meanPred = num(round(calib$mean_pred[i], 4)), actualShare = num(round(calib$actual_share[i], 4)),
  n = num(calib$n[i]))))

page_json <- obj(
  annual = annual_json, sizeBrackets = size_json, battery = battery_json,
  incomeOwnership = io_json, equity = eq_json, corr = corr_json,
  hist = hist_json, olsSample = pairs(ols_sample), residSample = pairs(resid_sample),
  calib = calib_json)

# --- Inject into docs/index.html ------------------------------------------------
page_path <- "docs/index.html"
page <- readLines(page_path, warn = FALSE)
start <- grep("PAGE_DATA_START", page)
end <- grep("PAGE_DATA_END", page)
stopifnot(length(start) == 1, length(end) == 1, end > start)
new_block <- c("/*PAGE_DATA_START*/", paste0("window.PAGE_DATA = ", page_json, ";"), "/*PAGE_DATA_END*/")
page <- c(page[seq_len(start - 1)], new_block, page[(end + 1):length(page)])
writeLines(page, page_path)

# --- Verification against output/tables ------------------------------------------
q01 <- read_csv("output/tables/q01_outcome_ppw_distribution.csv", show_col_types = FALSE)
cat("Page data written to docs/index.html\n")
cat(sprintf("Histogram total (all bands): %s | q01 valid n: %s\n",
            format(sum(hist_all), big.mark = ","), format(q01$Valid_Price_per_Watt_N, big.mark = ",")))
cat(sprintf("Overall median: page %.4f | q01 %.4f\n", median(df$price_per_watt), q01$Median_Price_per_Watt_USD_W))
cat(sprintf("Low-income median: page %.3f | q07 4.500\n", band_median[1]))
cat(sprintf("Exact share above $4.50/W: page %.2f%% | q01 43.47%%\n", shares_all[ths == 4.5]))
cat(sprintf("OLS sample rows: %d | calibration bands: %d\n", nrow(ols_sample), nrow(calib)))
cat(sprintf("Page file size: %.1f KB\n", file.info(page_path)$size / 1024))
