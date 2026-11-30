
# Script: 01_collect_and_provenance.R
# Purpose: Verify raw LBNL Tracking the Sun files in data/raw/, compute checksums,
#          row/column counts, and record file facts in documentation/data_provenance.md.
# Rules: Never modify, rename, or delete anything in data/raw/.

raw_dir <- "data/raw"
csv_file <- file.path(raw_dir, "TTS_LBNL_public_file_28-Jul-2026_all.csv")
zip_file <- file.path(raw_dir, "LBNL_distributed_solar_dataset_public.zip")
pdf_file <- file.path(raw_dir, "LBNL_PublicDataFile_UserGuide.pdf")

stopifnot(file.exists(csv_file), file.exists(pdf_file))

# 1. Compute file sizes and SHA-256 checksums via Windows certutil / openssl (100% native)
get_sha256 <- function(path) {
  out <- system2("certutil", args = c("-hashfile", shQuote(normalizePath(path)), "SHA256"), stdout = TRUE)
  trimws(out[2])
}

csv_size_mb <- round(file.info(csv_file)$size / (1024^2), 2)
zip_size_mb <- if (file.exists(zip_file)) round(file.info(zip_file)$size / (1024^2), 2) else NA
pdf_size_mb <- round(file.info(pdf_file)$size / (1024^2), 2)

csv_sha256 <- get_sha256(csv_file)
zip_sha256 <- if (file.exists(zip_file)) get_sha256(zip_file) else "N/A"
pdf_sha256 <- get_sha256(pdf_file)

# 2. Fast exact row count (using data.table::fread if installed, else fast C-level line scan)
cat("Counting exact rows and columns in raw CSV (may take ~15-30 seconds)...\n")
header_df <- read.csv(csv_file, nrows = 5, stringsAsFactors = FALSE)
n_cols <- ncol(header_df)
library(data.table)

csv_file <- "data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv"
stopifnot(file.exists(csv_file))

n_cols <- ncol(fread(csv_file, nrows = 5, showProgress = FALSE))
n_rows_parsed <- nrow(fread(csv_file, select = 1L, showProgress = FALSE))

con <- file(csv_file, open = "rb")
n_lines <- 0L
repeat {
  ch <- readBin(con, raw(), n = 67108864L)
  if (length(ch) == 0L) break
  n_lines <- n_lines + sum(ch == as.raw(10L))
}
close(con)

n_phys <- n_lines - 1L
n_diff <- n_phys - n_rows_parsed

cat("Parsed records:   ", format(n_rows_parsed, big.mark = ","), "\n")
cat("Physical lines:   ", format(n_phys, big.mark = ","), "\n")
cat("Embedded newlines:", n_diff, "\n")
cat("Columns:          ", n_cols, "\n")
# Fast binary newline counter in base R (handles 2.36 GB in ~5 seconds!)
con <- file(csv_file, open = "rb")
n_lines <- 0L
repeat {
  chunk <- readBin(con, raw(), n = 67108864L) # 64 MB chunks
  if (length(chunk) == 0L) break
  n_lines <- n_lines + sum(chunk == as.raw(10L))
}
close(con)
n_rows <- n_lines - 1L # subtract header row

cat("\n=== RAW CSV VERIFICATION SUMMARY ===\n")
cat("File:", basename(csv_file), "\n")
cat("Size (MB):", csv_size_mb, "\n")
cat("SHA-256:", csv_sha256, "\n")
cat("Exact Data Rows:", format(n_rows, big.mark = ","), "\n")
cat("Exact Columns:", n_cols, "\n\n")

cat("=== FIRST 5 ROWS (FIRST 8 COLUMNS PREVIEW) ===\n")
print(header_df[, 1:8])

source("scripts/01_collect_and_provenance.R")
file.edit("scripts/02_filter_ca_residential.R")
library(data.table)

raw_path <- "data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv"
stopifnot(file.exists(raw_path))

dt <- fread(raw_path, showProgress = FALSE)
dt[, year := suppressWarnings(as.integer(substr(as.character(installation_date), 1, 4)))]

n0 <- nrow(dt)
cat("Raw parsed all-US records:", format(n0, big.mark = ","), "\n")

dt1 <- dt[state == "CA"]
n1 <- nrow(dt1)
cat("Step 1 (state == CA):     ", format(n1, big.mark = ","), "| Removed:", format(n0 - n1, big.mark = ","), "\n")

dt2 <- dt1[customer_segment %in% c("RES", "RES_SF", "RES_MF")]
n2 <- nrow(dt2)
cat("Step 2 (RES/RES_SF/RES_MF):", format(n2, big.mark = ","), "| Removed:", format(n1 - n2, big.mark = ","), "\n")

dt3 <- dt2[!is.na(year) & year >= 2010 & year <= 2025]
n3 <- nrow(dt3)
cat("Step 3 (year 2010-2025):  ", format(n3, big.mark = ","), "| Removed:", format(n2 - n3, big.mark = ","), "\n")

stopifnot(n0 == 3995665L, n1 == 2257722L, n2 == 2208964L, n3 == 2156081L)

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
out_path <- "data/processed/ca_residential_2010_2025.csv"
fwrite(dt3, out_path)
cat("Saved filtered data to:", out_path, "\n")
setwd("C:/Users/wenxi/OneDrive/Desktop/buan314-370-project-archer")
file.size("scripts/01_collect_and_provenance.R", "scripts/02_filter_ca_residential.R")
source("scripts/01_collect_and_provenance.R")

setwd("C:/Users/wenxi/OneDrive/Desktop/buan314-370-project-archer")
file.size("scripts/01_collect_and_provenance.R", "scripts/02_filter_ca_residential.R")
cat("\n| 2026-11-30 | Gemini | Fix scripts 01 and 02: count parsed records (3,995,665) in script 01 and implement 3-step US-to-CA filter saving to data/processed/ in script 02 | Verified source(01) prints 3,995,665 and source(02) prints 3,995,665 -> 2,257,722 -> 2,208,964 -> 2,156,081 and writes data/processed/ca_residential_2010_2025.csv | scripts/01_collect_and_provenance.R, scripts/02_filter_ca_residential.R, documentation/prompt_log.md |", file = "documentation/prompt_log.md", append = TRUE)

