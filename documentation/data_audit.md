# Raw Data Audit Report (Prompt 5.1)

- **Source File:** `data/raw/TTS_LBNL_public_file_28-Jul-2026_all.csv`
- **Total Raw Parsed Rows:** 3,995,665 | **Total Columns:** 94
- **California (`state == "CA"`):** 2,257,722 rows
- **Target Scope — CA Residential (`RES`, `RES_SF`, `RES_MF`):** 2,208,964 rows
- **Audit Timestamp:** 2026-12-06 14:52:34 PST

---

## 1. Column-by-Column Profile (CA Residential Scope)

| Column | Type | Missing Share | Distinct Values | Summary Statistics / Top Categories | Dictionary Status |
| :--- | :--- | :---: | :---: | :--- | :---: |
| `data_provider_1` | character | 0.00% | 6 | California Public Utilities Commission (2,170,042); Los Angeles Department of Water & Power (   33,718); Imperial Irrigation District (    4,015) | Verify vs. LBNL Dictionary |
| `data_provider_2` | character | 0.00% | 6 | -1 (1,927,005); California Public Utilities Commission (  140,145); California Energy Commission (   88,782) | Verify vs. LBNL Dictionary |
| `system_ID_1` | character | 0.00% | 2,208,941 | -1 (24); 1000 ( 1); 1001 ( 1) | Verify vs. LBNL Dictionary |
| `system_ID_2` | character | 0.00% | 279,211 | -1 (1,926,622); PGE-SGIP-2006-1409 (       23); NS005LAX (       21) | Verify vs. LBNL Dictionary |
| `installation_date` | POSIXct | 0.00% | 7,974 | 2023-06-23 (3,869); 2023-06-26 (3,152); 2023-06-22 (3,035) | Verify vs. LBNL Dictionary |
| `PV_system_size_DC` | numeric | 0.00% | 105,228 | Min: -1 | Med: 5.72 | Mean: 6.72 | Max: 8.92e+03 | Verify vs. LBNL Dictionary |
| `total_installed_price` | numeric | 0.00% | 456,437 | Min: -1 | Med: 2.28e+04 | Mean: 2.66e+04 | Max: 1.59e+07 | Verify vs. LBNL Dictionary |
| `rebate_or_grant` | numeric | 0.00% | 29,332 | Min: -1 | Med: 0 | Mean: 668 | Max: 3.5e+06 | Verify vs. LBNL Dictionary |
| `customer_segment` | character | 0.00% | 3 | RES_SF (2,029,129); RES_MF (  104,004); RES (   75,831) | Verify vs. LBNL Dictionary |
| `expansion_system` | character | 0.00% | 3 | False (1,992,363); True (  195,049); -1 (   21,552) | Verify vs. LBNL Dictionary |
| `multiple_phase_system` | numeric | 0.00% | 2 | Min: 0 | Med: 0 | Mean: 0.00929 | Max: 1 | Verify vs. LBNL Dictionary |
| `TTS_link_ID` | character | 0.00% | 180,490 | -1 (1,837,928); tts_extension_id_40603 (      121); tts_extension_id_87275 (       22) | Verify vs. LBNL Dictionary |
| `new_construction` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.857 | Max: 1 | Verify vs. LBNL Dictionary |
| `tracking` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.0487 | Max: 1 | Verify vs. LBNL Dictionary |
| `ground_mounted` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.105 | Max: 1 | Verify vs. LBNL Dictionary |
| `zip_code` | character | 0.00% | 2,589 | 95648.0 (14,581); 92584.0 (13,193); 93727.0 (12,805) | Verify vs. LBNL Dictionary |
| `city` | character | 0.00% | 2,682 | SAN DIEGO (99,430); BAKERSFIELD (67,513); FRESNO (54,014) | Verify vs. LBNL Dictionary |
| `state` | character | 0.00% | 1 | CA (2,208,964) | Verify vs. LBNL Dictionary |
| `utility_service_territory` | character | 0.00% | 13 | Pacific Gas and Electric (1,028,614); Southern California Edison (  792,309); San Diego Gas and Electric (  349,063) | Verify vs. LBNL Dictionary |
| `third_party_owned` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.273 | Max: 1 | Verify vs. LBNL Dictionary |
| `third_party_owned_inferred` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.274 | Max: 1 | Verify vs. LBNL Dictionary |
| `third_party_owned_confidence` | character | 0.00% | 3 | H (2,207,860); L (    1,017); M (       87) | Verify vs. LBNL Dictionary |
| `loan_inferred` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.00736 | Max: 1 | Verify vs. LBNL Dictionary |
| `loan_inferred_confidence` | character | 0.00% | 4 | H (845,724); -1 (738,917); L (506,782) | Verify vs. LBNL Dictionary |
| `cash_inferred` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.218 | Max: 1 | Verify vs. LBNL Dictionary |
| `cash_inferred_confidence` | character | 0.00% | 4 | H (845,724); -1 (738,917); L (506,782) | Verify vs. LBNL Dictionary |
| `installer_name` | character | 0.00% | 10,513 | Sunrun (346,752); Tesla (259,805); Sunpower (132,414) | Verify vs. LBNL Dictionary |
| `self_installed` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.0241 | Max: 1 | Verify vs. LBNL Dictionary |
| `azimuth_1` | numeric | 0.00% | 372 | Min: -1 | Med: 180 | Mean: 159 | Max: 360 | Verify vs. LBNL Dictionary |
| `azimuth_2` | numeric | 0.00% | 362 | Min: -1 | Med: -1 | Mean: 4.01 | Max: 360 | Verify vs. LBNL Dictionary |
| `azimuth_3` | numeric | 0.00% | 362 | Min: -1 | Med: -1 | Mean: 0.444 | Max: 360 | Verify vs. LBNL Dictionary |
| `tilt_1` | numeric | 0.00% | 95 | Min: -1 | Med: 18 | Mean: 16.2 | Max: 90 | Verify vs. LBNL Dictionary |
| `tilt_2` | numeric | 0.00% | 69 | Min: -1 | Med: -1 | Mean: -0.446 | Max: 90 | Verify vs. LBNL Dictionary |
| `tilt_3` | numeric | 0.00% | 58 | Min: -1 | Med: -1 | Mean: -0.838 | Max: 90 | Verify vs. LBNL Dictionary |
| `module_manufacturer_1` | character | 0.00% | 358 | Hanwha Q CELLS (343,880); SunPower (254,609); -1 (229,839) | Verify vs. LBNL Dictionary |
| `module_model_1` | character | 0.00% | 8,353 | -1 (229,839); Q.PEAK DUO BLK ML-G10+ 400 ( 66,274); SPR-X21-350-BLK-E-AC ( 50,422) | Verify vs. LBNL Dictionary |
| `module_quantity_1` | numeric | 0.00% | 705 | Min: -1 | Med: 16 | Mean: 17.5 | Max: 1.39e+04 | Verify vs. LBNL Dictionary |
| `module_manufacturer_2` | character | 0.00% | 234 | -1 (2,055,233); Hanwha Q CELLS (   23,564); SunPower (   16,874) | Verify vs. LBNL Dictionary |
| `module_model_2` | character | 0.00% | 3,684 | -1 (2,055,233); Q.PEAK DUO BLK ML-G10+ 400 (    4,930); REC260PE (    4,613) | Verify vs. LBNL Dictionary |
| `module_quantity_2` | numeric | 0.00% | 347 | Min: -1 | Med: -1 | Mean: 0.241 | Max: 3.84e+03 | Verify vs. LBNL Dictionary |
| `module_manufacturer_3` | character | 0.00% | 160 | -1 (2,188,717); Hanwha Q CELLS (    2,359); SunPower (    2,250) | Verify vs. LBNL Dictionary |
| `module_model_3` | character | 0.00% | 1,789 | -1 (2,188,717); KU265-6ZPA (      545); SPR-327NE-WHT-D (      420) | Verify vs. LBNL Dictionary |
| `module_quantity_3` | numeric | 0.00% | 192 | Min: -1 | Med: -1 | Mean: -0.847 | Max: 3.18e+03 | Verify vs. LBNL Dictionary |
| `additional_modules` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.00565 | Max: 1 | Verify vs. LBNL Dictionary |
| `technology_module_1` | character | 0.00% | 6 | Mono-c-Si (1,578,044); Multi-c-Si (  398,766); -1 (  229,839) | Verify vs. LBNL Dictionary |
| `technology_module_2` | character | 0.00% | 6 | -1 (2,055,233); Mono-c-Si (  113,454); Multi-c-Si (   40,130) | Verify vs. LBNL Dictionary |
| `technology_module_3` | character | 0.00% | 5 | -1 (2,188,717); Mono-c-Si (   14,065); Multi-c-Si (    6,164) | Verify vs. LBNL Dictionary |
| `BIPV_module_1` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.102 | Max: 1 | Verify vs. LBNL Dictionary |
| `BIPV_module_2` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.93 | Max: 1 | Verify vs. LBNL Dictionary |
| `BIPV_module_3` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.991 | Max: 1 | Verify vs. LBNL Dictionary |
| `bifacial_module_1` | numeric | 0.00% | 2 | Min: -1 | Med: 0 | Mean: -0.104 | Max: 0 | Verify vs. LBNL Dictionary |
| `bifacial_module_2` | numeric | 0.00% | 2 | Min: -1 | Med: -1 | Mean: -0.93 | Max: 0 | Verify vs. LBNL Dictionary |
| `bifacial_module_3` | numeric | 0.00% | 2 | Min: -1 | Med: -1 | Mean: -0.991 | Max: 0 | Verify vs. LBNL Dictionary |
| `nameplate_capacity_module_1` | numeric | 0.00% | 192 | Min: -1 | Med: 325 | Mean: 298 | Max: 695 | Verify vs. LBNL Dictionary |
| `nameplate_capacity_module_2` | numeric | 0.00% | 146 | Min: -1 | Med: -1 | Mean: 21.9 | Max: 650 | Verify vs. LBNL Dictionary |
| `nameplate_capacity_module_3` | numeric | 0.00% | 110 | Min: -1 | Med: -1 | Mean: 1.9 | Max: 570 | Verify vs. LBNL Dictionary |
| `efficiency_module_1` | numeric | 0.00% | 3,086 | Min: -1 | Med: 0.197 | Mean: 0.0686 | Max: 0.32 | Verify vs. LBNL Dictionary |
| `efficiency_module_2` | numeric | 0.00% | 1,787 | Min: -1 | Med: -1 | Mean: -0.917 | Max: 0.238 | Verify vs. LBNL Dictionary |
| `efficiency_module_3` | numeric | 0.00% | 1,099 | Min: -1 | Med: -1 | Mean: -0.989 | Max: 0.235 | Verify vs. LBNL Dictionary |
| `inverter_manufacturer_1` | character | 0.00% | 168 | SolarEdge Technologies Ltd. (636,632); Enphase Energy, Inc. (401,763); Enphase Energy Inc. (339,513) | Verify vs. LBNL Dictionary |
| `inverter_model_1` | character | 0.00% | 1,944 | SE3800H-US [240V] (169,583); IQ8PLUS-72-2-US {240V} (113,700); SE7600H-US [240V] (111,983) | Verify vs. LBNL Dictionary |
| `inverter_quantity_1` | numeric | 0.00% | 235 | Min: -1 | Med: 1 | Mean: 8.37 | Max: 7.6e+03 | Verify vs. LBNL Dictionary |
| `inverter_manufacturer_2` | character | 0.00% | 112 | -1 (2,036,732); SolarEdge Technologies Ltd. (   61,653); Enphase Energy, Inc. (   19,141) | Verify vs. LBNL Dictionary |
| `inverter_model_2` | character | 0.00% | 1,183 | -1 (2,036,732); SE3800H-US [240V] (   21,244); SE7600H-US [240V] (    9,450) | Verify vs. LBNL Dictionary |
| `inverter_quantity_2` | numeric | 0.00% | 98 | Min: -1 | Med: -1 | Mean: -0.552 | Max: 288 | Verify vs. LBNL Dictionary |
| `inverter_manufacturer_3` | character | 0.00% | 69 | -1 (2,188,182); SolarEdge Technologies Ltd. (    6,646); Tesla Inc. (    2,325) | Verify vs. LBNL Dictionary |
| `inverter_model_3` | character | 0.00% | 674 | -1 (2,188,182); SE3800H-US [240V] (    2,354); 1538000-xx-y {240V} (    1,473) | Verify vs. LBNL Dictionary |
| `inverter_quantity_3` | numeric | 0.00% | 43 | Min: -1 | Med: -1 | Mean: -0.965 | Max: 102 | Verify vs. LBNL Dictionary |
| `additional_inverters` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: -0.000649 | Max: 1 | Verify vs. LBNL Dictionary |
| `micro_inverter_1` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.383 | Max: 1 | Verify vs. LBNL Dictionary |
| `micro_inverter_2` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.906 | Max: 1 | Verify vs. LBNL Dictionary |
| `micro_inverter_3` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.989 | Max: 1 | Verify vs. LBNL Dictionary |
| `built_in_meter_inverter_1` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.446 | Max: 1 | Verify vs. LBNL Dictionary |
| `built_in_meter_inverter_2` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.871 | Max: 1 | Verify vs. LBNL Dictionary |
| `built_in_meter_inverter_3` | numeric | 0.00% | 3 | Min: -1 | Med: -1 | Mean: -0.984 | Max: 1 | Verify vs. LBNL Dictionary |
| `output_capacity_inverter_1` | numeric | 0.00% | 545 | Min: -1 | Med: 3 | Mean: 3.28 | Max: 3.65e+03 | Verify vs. LBNL Dictionary |
| `output_capacity_inverter_2` | numeric | 0.00% | 356 | Min: -1 | Med: -1 | Mean: -0.564 | Max: 2e+03 | Verify vs. LBNL Dictionary |
| `output_capacity_inverter_3` | numeric | 0.00% | 223 | Min: -1 | Med: -1 | Mean: -0.946 | Max: 2.2e+03 | Verify vs. LBNL Dictionary |
| `DC_optimizer` | numeric | 0.00% | 3 | Min: -1 | Med: 0 | Mean: 0.291 | Max: 1 | Verify vs. LBNL Dictionary |
| `inverter_loading_ratio` | numeric | 0.00% | 129,756 | Min: -1 | Med: -1 | Mean: 0.0463 | Max: 2.5 | Verify vs. LBNL Dictionary |
| `roof_coverage_ratio` | numeric | 0.00% | 1,278,387 | Min: -1 | Med: 0.148 | Mean: -0.19 | Max: 1 | Verify vs. LBNL Dictionary |
| `battery_manufacturer` | character | 0.00% | 81 | -1 (1,932,569); Tesla Inc. (  145,930); Enphase Energy, Inc. (   43,315) | Verify vs. LBNL Dictionary |
| `battery_model` | character | 0.00% | 386 | -1 (1,932,569); AC Powerwall 2 (   45,326); RESU 10H Prime (   33,877) | Verify vs. LBNL Dictionary |
| `battery_rated_capacity_kW` | numeric | 0.00% | 1,532 | Min: -1 | Med: -1 | Mean: 0.604 | Max: 9.18e+03 | Verify vs. LBNL Dictionary |
| `battery_rated_capacity_kWh` | numeric | 0.00% | 1,190 | Min: -1 | Med: -1 | Mean: 3.77 | Max: 3.07e+05 | Verify vs. LBNL Dictionary |
| `battery_price` | numeric | 0.00% | 9,887 | Min: -1 | Med: -1 | Mean: 521 | Max: 5.07e+06 | Verify vs. LBNL Dictionary |
| `technology_type` | character | 0.00% | 3 | pv-only (1,849,183); pv+storage (  321,354); storage-only (   38,427) | Verify vs. LBNL Dictionary |
| `med_inc_HH_tract` | numeric | 0.00% | 22 | Min: -1 | Med: 100 | Mean: 102 | Max: 200 | Verify vs. LBNL Dictionary |
| `med_inc_HH_county` | numeric | 0.00% | 14 | Min: -1 | Med: 90 | Mean: 82.8 | Max: 160 | Verify vs. LBNL Dictionary |
| `med_inc_HH_state` | numeric | 0.00% | 4 | Min: -1 | Med: 90 | Mean: 80.1 | Max: 90 | Verify vs. LBNL Dictionary |
| `med_inc_owner_occ_HH_tract` | numeric | 0.00% | 22 | Min: -1 | Med: 120 | Mean: 116 | Max: 200 | Verify vs. LBNL Dictionary |
| `med_inc_owner_occ_HH_county` | numeric | 0.00% | 17 | Min: -1 | Med: 120 | Mean: 109 | Max: 200 | Verify vs. LBNL Dictionary |
| `med_inc_owner_occ_HH_state` | numeric | 0.00% | 4 | Min: -1 | Med: 120 | Mean: 107 | Max: 120 | Verify vs. LBNL Dictionary |
| `extensions_multiphase_id` | numeric | 0.00% | 2 | Min: -1 | Med: -1 | Mean: -0.83 | Max: 0 | Verify vs. LBNL Dictionary |

---

## 2. Identified Data Problems in CA Residential (Counts + 3 Example Rows)

### Problem 1A: Duplicated `system_ID_1` alone (24 rows involved)
| system_ID_1 | system_ID_2 | installation_date | PV_system_size_DC | total_installed_price |
| --- | --- | --- | --- | --- |
| -1 | -1 | 2011-06-21 |  1.35 | 16818.94 |
| -1 | -1 | 2011-07-28 | 13.80 | 85786.53 |
| -1 | -1 | 2011-08-18 |  7.60 | 42209.73 |

### Problem 2: Missing (`0` rows) or Implausible `total_installed_price` (<= 0 or > $500,000: `219,459` rows)
| system_ID_1 | installation_date | PV_system_size_DC | total_installed_price | third_party_owned |
| --- | --- | --- | --- | --- |
| LADWP-00001-Legacy | 2007-07-12 | 4.80 | -1 | 0 |
| LADWP-00003-Legacy | 2001-10-19 | 3.60 | -1 | 0 |
| LADWP-00005-Legacy | 2002-10-25 | 2.64 | -1 | 0 |

### Problem 3: Missing (`0` rows) or Implausible Residential `PV_system_size_DC` (<= 0 or > 100 kW: `41,492` rows)
| system_ID_1 | customer_segment | PV_system_size_DC | total_installed_price |
| --- | --- | --- | --- |
| LADWP-03031-Legacy | RES_MF | 122.36 |      -1 |
| LADWP-04820-Legacy | RES_SF | 263.26 | 1456153 |
| LADWP-04889-Legacy | RES_MF | 157.92 |  849610 |

### Problem 4: Extreme Implied `price_per_watt` (< $0.50/W or > $25/W): `292,693` rows
| system_ID_1 | PV_system_size_DC | total_installed_price | implied_ppw | third_party_owned |
| --- | --- | --- | --- | --- |
| LADWP-00001-Legacy | 4.80 | -1 | -0.0002083333 | 0 |
| LADWP-00003-Legacy | 3.60 | -1 | -0.0002777778 | 0 |
| LADWP-00005-Legacy | 2.64 | -1 | -0.0003787879 | 0 |

### Problem 5: Missing or Out-of-Period `installation_date` (outside 2010–2025): `52,883` rows
| system_ID_1 | installation_date | PV_system_size_DC | total_installed_price |
| --- | --- | --- | --- |
| LADWP-00001-Legacy | 2007-07-12 | 4.80 | -1 |
| LADWP-00003-Legacy | 2001-10-19 | 3.60 | -1 |
| LADWP-00005-Legacy | 2002-10-25 | 2.64 | -1 |

### Problem 6 (city): Inconsistent Spelling/Case (2285 variants found, e.g., Los Angeles, Marina Del Rey, Sun Valley, Sunland, Chatsworth)
| system_ID_1 | city | installation_date |
| --- | --- | --- |
| LADWP-00001-Legacy | Los Angeles | 2007-07-12 |
| LADWP-00003-Legacy | Marina Del Rey | 2001-10-19 |
| LADWP-00005-Legacy | Sun Valley | 2002-10-25 |

### Problem 7: Numeric-looking Columns Stored as Character (23 cols: `data_provider_2`, `system_ID_2`, `TTS_link_ID`, `zip_code`, `loan_inferred_confidence`, `cash_inferred_confidence`, `module_manufacturer_1`, `module_model_1`, `module_manufacturer_2`, `module_model_2`, `module_manufacturer_3`, `module_model_3`, `technology_module_1`, `technology_module_2`, `technology_module_3`, `inverter_manufacturer_1`, `inverter_model_1`, `inverter_manufacturer_2`, `inverter_model_2`, `inverter_manufacturer_3`, `inverter_model_3`, `battery_manufacturer`, `battery_model`)
| system_ID_1 | data_provider_2 | system_ID_2 | TTS_link_ID | zip_code |
| --- | --- | --- | --- | --- |
| LADWP-00001-Legacy | -1 | -1 | -1 | 90068 |
| LADWP-00003-Legacy | -1 | -1 | -1 | 90292 |
| LADWP-00005-Legacy | -1 | -1 | -1 | 91352 |

