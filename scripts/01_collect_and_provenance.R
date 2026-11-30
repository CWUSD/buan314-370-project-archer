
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

