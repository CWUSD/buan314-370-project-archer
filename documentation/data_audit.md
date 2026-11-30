# Data Audit — US-to-CA Scope Reduction Accounting

| Step | Filter Applied | Rows Before | Rows Removed | Rows After |
| :--- | :--- | ---: | ---: | ---: |
| 0 | Raw parsed all-US records | - | - | 3,995,665 |
| 1 | Keep state == CA | 3,995,665 | 1,737,943 | 2,257,722 |
| 2 | Keep customer_segment in (RES, RES_SF, RES_MF) | 2,257,722 | 48,758 | 2,208,964 |
| 3 | Keep installation year 2010-2025 | 2,208,964 | 52,883 | 2,156,081 |
