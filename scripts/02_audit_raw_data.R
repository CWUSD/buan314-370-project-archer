# ==============================================================================
# Script: scripts/02_audit_raw_data.R
# Purpose: Part 5 (Prompt 5.1) - Read-only audit of raw data before cleaning.
# Constraints: Report only. Fix nothing, drop nothing, save no new data file.
# ==============================================================================

library(tidyverse)
library(lubridate)

raw_files  <- list.files("data/raw", full.names = TRUE)
raw_csv    <- raw_files[grepl("\\.csv$", raw_files, ignore.case = TRUE)][1]
dict_files <- raw_files[!grepl("\\.csv$", raw_files, ignore.case = TRUE)]

if (is.na(raw_csv)) stop("在 data/raw/ 下未找到原始 .csv 文件！")

# 如果当前内存里已经有 df_raw 就直接复用，省去重复读取的时间
if (!exists("df_raw")) {
  message("正在读取原始数据（只读审计，绝不修改）: ", basename(raw_csv))
  df_raw <- read_csv(
    raw_csv,
    na = c("", "NA", "N/A", "null", "NULL", "-9999", "-999"),
    show_col_types = FALSE
  )
}

n_raw_total <- nrow(df_raw)
n_raw_cols  <- ncol(df_raw)

dict_cols <- character(0)
if (length(dict_files) > 0) {
  txt_dicts <- dict_files[grepl("\\.(txt|md|csv)$", dict_files, ignore.case = TRUE)]
  if (length(txt_dicts) > 0) {
    dict_text <- paste(readLines(txt_dicts[1], warn = FALSE), collapse = " ")
    dict_cols <- names(df_raw)[sapply(names(df_raw), function(cn) grepl(paste0("\\b", cn, "\\b"), dict_text))]
  }
}

# 内存中界定研究范围基准（仅用于统计计数，不修改、不保存文件）
ca_all <- df_raw |> filter(state == "CA")
ca_res <- ca_all |> filter(customer_segment %in% c("RES", "RES_SF", "RES_MF"))

format_examples <- function(sub_df, cols_to_show, n = 3) {
  if (nrow(sub_df) == 0) return("_No examples found (0 rows)._\n")
  cols_valid <- intersect(cols_to_show, names(sub_df))
  ex <- sub_df |> select(all_of(cols_valid)) |> head(n)
  header <- paste0("| ", paste(names(ex), collapse = " | "), " |")
  sep    <- paste0("| ", paste(rep("---", ncol(ex)), collapse = " | "), " |")
  rows   <- apply(ex, 1, function(r) {
    val <- gsub("\\|", "/", as.character(r))
    val <- gsub("[\r\n]+", " ", val)
    paste0("| ", paste(val, collapse = " | "), " |")
  })
  paste(c(header, sep, rows, ""), collapse = "\n")
}

hdr_1 <- "# Raw Data Audit Report (Prompt 5.1)"
hdr_2 <- sprintf("- **Source File:** `%s`", raw_csv)
hdr_3 <- sprintf("- **Total Raw Parsed Rows:** %s | **Total Columns:** %d", format(n_raw_total, big.mark = ","), n_raw_cols)
hdr_4 <- sprintf("- **California (`state == \"CA\"`):** %s rows", format(nrow(ca_all), big.mark = ","))
hdr_5 <- sprintf("- **Target Scope — CA Residential (`RES`, `RES_SF`, `RES_MF`):** %s rows", format(nrow(ca_res), big.mark = ","))
hdr_6 <- sprintf("- **Audit Timestamp:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"))

audit_lines <- c(
  hdr_1, "", hdr_2, hdr_3, hdr_4, hdr_5, hdr_6, "", "---", "",
  "## 1. Column-by-Column Profile (CA Residential Scope)", "",
  "| Column | Type | Missing Share | Distinct Values | Summary Statistics / Top Categories | Dictionary Status |",
  "| :--- | :--- | :---: | :---: | :--- | :---: |"
)

for (col_name in names(ca_res)) {
  x <- ca_res[[col_name]]
  col_type <- class(x)[1]
  miss_pct <- sprintf("%.2f%%", mean(is.na(x)) * 100)
  n_dist   <- format(n_distinct(x, na.rm = TRUE), big.mark = ",")
  in_dict  <- ifelse(length(dict_cols) == 0, "Verify vs. LBNL Dictionary", ifelse(col_name %in% dict_cols, "Documented", "UNDOCUMENTED"))
  
  if (is.numeric(x)) {
    if (all(is.na(x))) {
      stat_str <- "All NA"
    } else {
      stat_str <- sprintf(
        "Min: %.3g | Med: %.3g | Mean: %.3g | Max: %.3g",
        min(x, na.rm = TRUE), median(x, na.rm = TRUE),
        mean(x, na.rm = TRUE), max(x, na.rm = TRUE)
      )
    }
  } else {
    top_vals <- sort(table(x, useNA = "no"), decreasing = TRUE)
    if (length(top_vals) == 0) {
      stat_str <- "All NA"
    } else {
      top_n <- head(top_vals, 3)
      stat_str <- paste0(names(top_n), " (", format(as.integer(top_n), big.mark = ","), ")", collapse = "; ")
      stat_str <- gsub("\\|", "/", stat_str)
      stat_str <- gsub("[\r\n]+", " ", stat_str)
    }
  }
  
  audit_lines <- c(audit_lines, sprintf("| `%s` | %s | %s | %s | %s | %s |", col_name, col_type, miss_pct, n_dist, stat_str, in_dict))
}

audit_lines <- c(audit_lines, "", "---", "", "## 2. Identified Data Problems in CA Residential (Counts + 3 Example Rows)", "")

if ("system_ID_1" %in% names(ca_res)) {
  dup_id1 <- ca_res |> filter(!is.na(system_ID_1)) |> group_by(system_ID_1) |> filter(n() > 1) |> ungroup()
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 1A: Duplicated `system_ID_1` alone (%s rows involved)", format(nrow(dup_id1), big.mark = ",")),
    format_examples(dup_id1, c("data_provider", "system_ID_1", "system_ID_2", "installation_date", "PV_system_size_DC", "total_installed_price"))
  )
}

if (all(c("data_provider", "system_ID_1") %in% names(ca_res))) {
  dup_comp <- ca_res |> filter(!is.na(system_ID_1)) |> group_by(data_provider, system_ID_1) |> filter(n() > 1) |> ungroup()
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 1B: Duplicated Composite Key `data_provider + system_ID_1` (%s rows involved)", format(nrow(dup_comp), big.mark = ",")),
    format_examples(dup_comp, c("data_provider", "system_ID_1", "system_ID_2", "installation_date", "PV_system_size_DC", "total_installed_price"))
  )
}

if ("total_installed_price" %in% names(ca_res)) {
  na_price  <- sum(is.na(ca_res$total_installed_price))
  bad_price <- ca_res |> filter(!is.na(total_installed_price) & (total_installed_price <= 0 | total_installed_price > 500000))
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 2: Missing (`%s` rows) or Implausible `total_installed_price` (<= 0 or > $500,000: `%s` rows)",
            format(na_price, big.mark = ","), format(nrow(bad_price), big.mark = ",")),
    format_examples(bad_price, c("data_provider", "system_ID_1", "installation_date", "PV_system_size_DC", "total_installed_price", "third_party_owned"))
  )
}

if ("PV_system_size_DC" %in% names(ca_res)) {
  na_size  <- sum(is.na(ca_res$PV_system_size_DC))
  bad_size <- ca_res |> filter(!is.na(PV_system_size_DC) & (PV_system_size_DC <= 0 | PV_system_size_DC > 100))
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 3: Missing (`%s` rows) or Implausible Residential `PV_system_size_DC` (<= 0 or > 100 kW: `%s` rows)",
            format(na_size, big.mark = ","), format(nrow(bad_size), big.mark = ",")),
    format_examples(bad_size, c("data_provider", "system_ID_1", "customer_segment", "PV_system_size_DC", "total_installed_price"))
  )
}

if (all(c("total_installed_price", "PV_system_size_DC") %in% names(ca_res))) {
  bad_ppw <- ca_res |>
    mutate(implied_ppw = total_installed_price / (PV_system_size_DC * 1000)) |>
    filter(!is.na(implied_ppw) & (implied_ppw < 0.5 | implied_ppw > 25))
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 4: Extreme Implied `price_per_watt` (< $0.50/W or > $25/W): `%s` rows", format(nrow(bad_ppw), big.mark = ",")),
    format_examples(bad_ppw, c("data_provider", "system_ID_1", "PV_system_size_DC", "total_installed_price", "implied_ppw", "third_party_owned"))
  )
}

if ("installation_date" %in% names(ca_res)) {
  parsed_d <- suppressWarnings(as.Date(ca_res$installation_date))
  bad_dates <- ca_res |>
    mutate(d_clean = parsed_d, yr = year(d_clean)) |>
    filter(is.na(d_clean) | yr < 2010 | yr > 2025)
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 5: Missing or Out-of-Period `installation_date` (outside 2010–2025): `%s` rows", format(nrow(bad_dates), big.mark = ",")),
    format_examples(bad_dates, c("data_provider", "system_ID_1", "installation_date", "PV_system_size_DC", "total_installed_price"))
  )
}

cat_cols <- intersect(c("customer_segment", "third_party_owned", "technology_module_1", "installer_name", "city"), names(ca_res))
for (cc in cat_cols) {
  vals <- unique(na.omit(as.character(ca_res[[cc]])))
  norm_vals <- str_squish(tolower(vals))
  if (length(vals) != length(unique(norm_vals))) {
    dup_norms <- norm_vals[duplicated(norm_vals)]
    variants <- vals[norm_vals %in% dup_norms]
    ex_rows <- ca_res |> filter(.data[[cc]] %in% head(variants, 3))
    audit_lines <- c(
      audit_lines,
      sprintf("### Problem 6 (%s): Inconsistent Spelling/Case (%d variants found, e.g., %s)",
              cc, length(variants), paste(head(variants, 5), collapse = ", ")),
      format_examples(ex_rows, c("data_provider", "system_ID_1", cc, "installation_date"))
    )
  }
}

char_cols <- names(ca_res)[sapply(ca_res, is.character)]
suspected_num <- c()
for (ch in char_cols) {
  non_na <- na.omit(ca_res[[ch]])
  if (length(non_na) > 0) {
    num_test <- suppressWarnings(as.numeric(head(non_na, 5000)))
    if (mean(!is.na(num_test)) > 0.8) {
      suspected_num <- c(suspected_num, ch)
    }
  }
}
if (length(suspected_num) > 0) {
  audit_lines <- c(
    audit_lines,
    sprintf("### Problem 7: Numeric-looking Columns Stored as Character (%d cols: `%s`)",
            length(suspected_num), paste(suspected_num, collapse = "`, `")),
    format_examples(ca_res, c("system_ID_1", head(suspected_num, 4)))
  )
}

writeLines(audit_lines, "documentation/data_audit.md")

log_entry <- sprintf(
  "| %s | Run Prompt 5.1 raw data audit script without modifying or saving data | Audited %s raw rows (%s CA residential rows) across %d columns and saved column profile plus problem examples to `documentation/data_audit.md`. | `scripts/02_audit_raw_data.R`, `documentation/data_audit.md`, `documentation/prompt_log.md` |",
  Sys.Date(), format(n_raw_total, big.mark = ","), format(nrow(ca_res), big.mark = ","), n_raw_cols
)
cat(log_entry, "\n", file = "documentation/prompt_log.md", append = TRUE)

cat("\n=== Audit Complete! Summary of Section 2 (Problems & Counts) ===\n")
sec2_start <- which(audit_lines == "## 2. Identified Data Problems in CA Residential (Counts + 3 Example Rows)")
cat(paste(audit_lines[sec2_start:length(audit_lines)], collapse = "\n"), "\n")

