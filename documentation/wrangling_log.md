# Wrangling Log

| Step | Script | Action | Reason | Rows Before | Rows Removed | Rows After |
| :--- | :--- | :--- | :--- | ---: | ---: | ---: |
| 1 | scripts/02_filter_ca_residential.R | Filter state == CA | Restrict to California | 3,995,665 | 1,737,943 | 2,257,722 |
| 2 | scripts/02_filter_ca_residential.R | Filter RES/RES_SF/RES_MF | Include all residential segments | 2,257,722 | 48,758 | 2,208,964 |
| 3 | scripts/02_filter_ca_residential.R | Filter year 2010-2025 | Restrict to study period | 2,208,964 | 52,883 | 2,156,081 |
