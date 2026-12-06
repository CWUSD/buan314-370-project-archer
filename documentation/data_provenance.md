# Data Provenance

| Field | Details |
| :--- | :--- |
| **Source and publisher** | **Dataset:** *Tracking the Sun* Public Data File (2026 Release). **Publisher:** Electricity Markets and Policy Department, Lawrence Berkeley National Laboratory (LBNL), U.S. Department of Energy. |
| **Address and date** | **Landing Page:** `https://emp.lbl.gov/tracking-the-sun` | **Recorded Timestamp:** 2026-12-06 13:14:42 PST |
| **Version** | July 28, 2026 public release (`TTS_LBNL_public_file_28-Jul-2026_all.csv`), covering U.S. distributed solar PV installations through end-of-year 2025. |
| **License and citation** | **Terms:** Publicly released by LBNL for academic and research use. **Citation:** Barbose, G., Darghouth, N., O'Shaughnessy, E., & Forrester, S. (2026). *Tracking the Sun: Pricing and Design Trends for Distributed Photovoltaic Systems in the United States*. Lawrence Berkeley National Laboratory. |
| **How obtained** | **Manual click-through download:** Visited `https://emp.lbl.gov/tracking-the-sun` -> selected Download the Data -> completed public user registration form -> saved `TTS_LBNL_public_file_28-Jul-2026_all.csv` and Data Dictionary into `data/raw/` without opening in Excel. |
| **File facts** | **File:** `TTS_LBNL_public_file_28-Jul-2026_all.csv` | **Size:** 2,423,981,133 bytes (2311.69 MB) | **MD5:** `3bedcb7b9cd2120c8656211906212055` | **Dimensions:** 3,995,665 parsed rows x 94 cols (3,996,415 physical lines minus 750 embedded newlines = 3,995,665 logical records) | **Dictionary:** `LBNL_distributed_solar_dataset_public.zip` (240.59 MB, MD5: `5d1641a5571ebf4911f6145299c4e9de`); `LBNL_PublicDataFile_UserGuide.pdf` (1.19 MB, MD5: `7598527718f6ba15330160cda0a5c1e2`) |
| **What it covers** | **Unit:** One grid-connected distributed solar PV installation. **Scope:** U.S. states through 2025 (narrowed in Part 5 to California residential `RES`, `RES_SF`, `RES_MF` from 2010–2025). **Collection:** Compiled and standardized by LBNL from state agencies, utilities, and incentive programs. |
| **Known limits** | 1. Third-party-owned (TPO) systems frequently omit `total_installed_price` or report appraised values/outliers. 2. Early-year coverage varies by state, though California (CPUC/NEM) has near-complete residential coverage from 2010–2025. 3. Battery storage and segment sub-categories (`RES_SF`, `RES_MF`) expanded in later reporting years. |
