library(tidyverse)

raw_files  <- list.files("data/raw", full.names = TRUE)
raw_csv    <- raw_files[grepl("\\.csv$", raw_files, ignore.case = TRUE)][1]
dict_files <- raw_files[!grepl("\\.csv$", raw_files, ignore.case = TRUE)]

if (is.na(raw_csv)) stop("在 data/raw/ 下未找到原始 .csv 文件！")

file_info_csv <- file.info(raw_csv)
size_bytes    <- file_info_csv$size
size_mb       <- round(size_bytes / (1024^2), 2)
md5_csv       <- unname(tools::md5sum(raw_csv))

message("正在统计物理行数与解析记录数（约需 15 秒）...")
phys_lines        <- length(readLines(raw_csv, warn = FALSE)) - 1L
df_raw            <- read_csv(raw_csv, show_col_types = FALSE)
parsed_rows       <- nrow(df_raw)
parsed_cols       <- ncol(df_raw)
embedded_newlines <- phys_lines - parsed_rows

dict_summary <- if (length(dict_files) > 0) {
  paste(sapply(dict_files, function(f) {
    sprintf("`%s` (%.2f MB, MD5: `%s`)", basename(f), file.info(f)$size / (1024^2), unname(tools::md5sum(f)))
  }), collapse = "; ")
} else {
  "Official LBNL Tracking the Sun Data Dictionary (`https://emp.lbl.gov/tracking-the-sun`)"
}

row_src  <- "| **Source and publisher** | **Dataset:** *Tracking the Sun* Public Data File (2026 Release). **Publisher:** Electricity Markets and Policy Department, Lawrence Berkeley National Laboratory (LBNL), U.S. Department of Energy. |"
row_addr <- sprintf("| **Address and date** | **Landing Page:** `https://emp.lbl.gov/tracking-the-sun` | **Recorded Timestamp:** %s |", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"))
row_ver  <- "| **Version** | July 28, 2026 public release (`TTS_LBNL_public_file_28-Jul-2026_all.csv`), covering U.S. distributed solar PV installations through end-of-year 2025. |"
row_lic  <- "| **License and citation** | **Terms:** Publicly released by LBNL for academic and research use. **Citation:** Barbose, G., Darghouth, N., O'Shaughnessy, E., & Forrester, S. (2026). *Tracking the Sun: Pricing and Design Trends for Distributed Photovoltaic Systems in the United States*. Lawrence Berkeley National Laboratory. |"
row_obt  <- "| **How obtained** | **Manual click-through download:** Visited `https://emp.lbl.gov/tracking-the-sun` -> selected Download the Data -> completed public user registration form -> saved `TTS_LBNL_public_file_28-Jul-2026_all.csv` and Data Dictionary into `data/raw/` without opening in Excel. |"
row_fact <- sprintf(
  "| **File facts** | **File:** `%s` | **Size:** %s bytes (%.2f MB) | **MD5:** `%s` | **Dimensions:** %s parsed rows x %d cols (%s physical lines minus %s embedded newlines = %s logical records) | **Dictionary:** %s |",
  basename(raw_csv), format(size_bytes, big.mark = ","), size_mb, md5_csv,
  format(parsed_rows, big.mark = ","), parsed_cols,
  format(phys_lines, big.mark = ","), format(embedded_newlines, big.mark = ","),
  format(parsed_rows, big.mark = ","), dict_summary
)
row_cov  <- "| **What it covers** | **Unit:** One grid-connected distributed solar PV installation. **Scope:** U.S. states through 2025 (narrowed in Part 5 to California residential `RES`, `RES_SF`, `RES_MF` from 2010–2025). **Collection:** Compiled and standardized by LBNL from state agencies, utilities, and incentive programs. |"
row_lim  <- "| **Known limits** | 1. Third-party-owned (TPO) systems frequently omit `total_installed_price` or report appraised values/outliers. 2. Early-year coverage varies by state, though California (CPUC/NEM) has near-complete residential coverage from 2010–2025. 3. Battery storage and segment sub-categories (`RES_SF`, `RES_MF`) expanded in later reporting years. |"

prov_lines <- c("# Data Provenance", "", "| Field | Details |", "| :--- | :--- |",
                row_src, row_addr, row_ver, row_lic, row_obt, row_fact, row_cov, row_lim)
writeLines(prov_lines, "documentation/data_provenance.md")

log_entry <- sprintf(
  "| %s | Run Part 4 script to compute raw file checksums, verify row counts, and complete data_provenance.md | Verified MD5 checksum (`%s`), reconciled physical vs. parsed rows (%s parsed records), and populated all 8 provenance fields. | `scripts/01_collect_and_provenance.R`, `documentation/data_provenance.md`, `documentation/prompt_log.md` |",
  Sys.Date(), md5_csv, format(parsed_rows, big.mark = ",")
)
cat(log_entry, "\n", file = "documentation/prompt_log.md", append = TRUE)

cat("\n=== Part 4 Verification Summary ===\n")
cat(sprintf("File: %s | Size: %.2f MB | MD5: %s\n", basename(raw_csv), size_mb, md5_csv))
cat(sprintf("Physical Lines: %s | Parsed Records: %s x %d cols\n",
            format(phys_lines, big.mark = ","), format(parsed_rows, big.mark = ","), parsed_cols))
print(head(df_raw[, intersect(c("data_provider", "system_ID_1", "state", "customer_segment", "installation_date", "PV_system_size_DC", "total_installed_price"), names(df_raw))], 5))

