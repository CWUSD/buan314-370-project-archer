# ==============================================================================
# Script: scripts/07_eda_charts.R
# Purpose: Prompt 7.2 - Generate publication-grade EDA figures (fig02 - fig06)
#          aligned with documentation/eda_plan.md and 07_theme_and_palette.R.
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================

library(tidyverse)
library(scales)

source("scripts/07_theme_and_palette.R")

cat("Loading cleaned dataset for Part 7 figures...\n")
df <- readRDS("data/processed/ca_res_solar_2010_2025_clean.rds")

# Prepare standardized factor labels matching PAL_OWNERSHIP / PAL_BATTERY / PAL_INCOME
df <- df |>
  mutate(
    ownership_label = factor(
      case_when(
        tpo_bin == 0L ~ "Host-Owned",
        tpo_bin == 1L ~ "Third-Party Owned",
        TRUE          ~ NA_character_
      ),
      levels = c("Host-Owned", "Third-Party Owned")
    ),
    battery_label = factor(
      ifelse(has_battery == 1L, "With Battery", "Solar-Only"),
      levels = c("Solar-Only", "With Battery")
    ),
    income_band = factor(
      case_when(
        rel_tract_income < 0.80  ~ "<80% (Low-Income)",
        rel_tract_income < 1.00  ~ "80-100%",
        rel_tract_income <= 1.20 ~ "100-120%",
        rel_tract_income > 1.20  ~ ">120% (High-Income)",
        TRUE                     ~ NA_character_
      ),
      levels = c("<80% (Low-Income)", "80-100%", "100-120%", ">120% (High-Income)")
    ),
    size_bin = factor(
      case_when(
        PV_system_size_DC <= 4  ~ "<=4 kW",
        PV_system_size_DC <= 6  ~ "4-6 kW",
        PV_system_size_DC <= 8  ~ "6-8 kW",
        PV_system_size_DC <= 10 ~ "8-10 kW",
        PV_system_size_DC <= 15 ~ "10-15 kW",
        TRUE                    ~ ">15 kW"
      ),
      levels = c("<=4 kW", "4-6 kW", "6-8 kW", "8-10 kW", "10-15 kW", ">15 kW")
    )
  )

# ==============================================================================
# fig02: Price per Watt Distribution & $4.50/W High-Cost Threshold (Q1)
# ==============================================================================
med_ppw <- median(df$price_per_watt, na.rm = TRUE)
pct_hi  <- mean(df$high_cost_bin == 1L, na.rm = TRUE) * 100

fig02 <- df |>
  filter(price_per_watt <= 12) |>
  ggplot(aes(x = price_per_watt)) +
  geom_histogram(
    aes(y = after_stat(density)),
    bins = 60, fill = PAL_PRIMARY, alpha = 0.75, color = "white", linewidth = 0.2
  ) +
  geom_density(color = PAL_DARK, linewidth = 0.8) +
  geom_vline(xintercept = med_ppw, linetype = "solid", color = PAL_DARK, linewidth = 0.9) +
  geom_vline(xintercept = 4.50, linetype = "dashed", color = PAL_ACCENT, linewidth = 0.9) +
  annotate(
    "label", x = med_ppw - 0.15, y = 0.27, hjust = 1, size = 3.3,
    label = sprintf("Median: $%.2f/W", med_ppw),
    fill = "white", color = PAL_DARK, fontface = "bold"
  ) +
  annotate(
    "label", x = 5.45, y = 0.34, hjust = 0, size = 3.3,
    label = sprintf("High-Cost Threshold: $4.50/W\n(%.2f%% of systems exceed)", pct_hi),
    fill = "white", color = PAL_ACCENT, fontface = "bold"
  ) +
  scale_x_continuous(labels = dollar_format(accuracy = 1), breaks = seq(0, 12, 2)) +
  labs(
    title    = "43.5% of California Residential Solar Systems Exceed the $4.50/W Threshold",
    subtitle = "Right-skewed distribution of installed price per watt (display truncated at $12/W; full range $0.50-$25.00/W)",
    x        = "Installed Price per Watt ($/W DC)",
    y        = "Density",
    caption  = SOLAR_CAPTION
  ) +
  theme_solar()

save_solar_fig(fig02, "fig02_ppw_distribution.png", width = 9, height = 5.2)

# ==============================================================================
# fig03: Annual Price Trend & NEM 3.0 Battery Surge (Q3)
# ==============================================================================
q3_annual <- df |>
  group_by(install_year) |>
  summarise(
    med_ppw  = median(price_per_watt, na.rm = TRUE),
    p25_ppw  = quantile(price_per_watt, 0.25, na.rm = TRUE),
    p75_ppw  = quantile(price_per_watt, 0.75, na.rm = TRUE),
    pct_batt = mean(has_battery == 1L, na.rm = TRUE) * 100,
    pct_tpo  = mean(tpo_bin == 1L, na.rm = TRUE) * 100,
    .groups  = "drop"
  )

q3_long <- bind_rows(
  q3_annual |>
    transmute(
      install_year,
      panel = "A. Median Installed Price per Watt ($/W DC) with IQR",
      series = "Median $/W",
      val = med_ppw, ymin = p25_ppw, ymax = p75_ppw
    ),
  q3_annual |>
    transmute(
      install_year,
      panel = "B. Battery Pairing & Third-Party Ownership Share (%)",
      series = "With Battery (%)",
      val = pct_batt, ymin = NA_real_, ymax = NA_real_
    ),
  q3_annual |>
    transmute(
      install_year,
      panel = "B. Battery Pairing & Third-Party Ownership Share (%)",
      series = "Third-Party Owned (%)",
      val = pct_tpo, ymin = NA_real_, ymax = NA_real_
    )
)

fig03 <- ggplot(q3_long, aes(x = install_year, y = val, color = series)) +
  geom_ribbon(
    data = filter(q3_long, !is.na(ymin)),
    aes(ymin = ymin, ymax = ymax),
    fill = PAL_PRIMARY, alpha = 0.18, color = NA
  ) +
  geom_vline(xintercept = 2023, linetype = "dashed", color = PAL_AMBER, linewidth = 0.8) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(
    values = c(
      "Median $/W"            = PAL_PRIMARY,
      "With Battery (%)"      = PAL_ACCENT,
      "Third-Party Owned (%)" = PAL_SECONDARY
    ),
    name = NULL
  ) +
  scale_x_continuous(breaks = seq(2010, 2025, 2)) +
  labs(
    title    = "After NEM 3.0, Battery Pairing Surged 6x and Median Price Rebounded",
    subtitle = "Battery share jumped from 11.9% (2022) to 74.8% (2025), lifting median price to $4.61/W (dashed line = 2023 NEM 3.0)",
    x        = "Installation Year",
    y        = NULL,
    caption  = SOLAR_CAPTION
  ) +
  theme_solar()

save_solar_fig(fig03, "fig03_time_trend_nem3.png", width = 9.5, height = 6.8)

# ==============================================================================
# fig04: Economies of Scale & Battery Storage Premium (Q4 & Q6)
# ==============================================================================
q4_q6 <- df |>
  group_by(size_bin, battery_label) |>
  summarise(
    n       = n(),
    med_ppw = median(price_per_watt, na.rm = TRUE),
    p25_ppw = quantile(price_per_watt, 0.25, na.rm = TRUE),
    p75_ppw = quantile(price_per_watt, 0.75, na.rm = TRUE),
    .groups = "drop"
  )

fig04 <- ggplot(q4_q6, aes(x = size_bin, y = med_ppw, color = battery_label, group = battery_label)) +
  geom_ribbon(aes(ymin = p25_ppw, ymax = p75_ppw, fill = battery_label), alpha = 0.15, color = NA) +
  geom_line(linewidth = 1.15) +
  geom_point(size = 2.8) +
  geom_text(
    aes(label = sprintf("$%.2f", med_ppw)),
    vjust = -1.1, size = 3.1, fontface = "bold", show.legend = FALSE
  ) +
  geom_hline(yintercept = 4.50, linetype = "dashed", color = PAL_NEUTRAL, linewidth = 0.6) +
  scale_color_manual(values = PAL_BATTERY, name = "System Configuration") +
  scale_fill_manual(values = PAL_BATTERY, guide = "none") +
  scale_y_continuous(labels = dollar_format(accuracy = 0.5), limits = c(2.5, 8.8)) +
  labs(
    title    = "Unit Costs Fall with System Size, While Battery Storage Adds a Steep Premium",
    subtitle = "Median $/W DC (lines) and IQR (shaded bands) across PV capacity tiers; dashed line = $4.50/W threshold",
    x        = "PV System Capacity Tier (kW DC)",
    y        = "Median Installed Price per Watt ($/W DC)",
    caption  = SOLAR_CAPTION
  ) +
  theme_solar()

save_solar_fig(fig04, "fig04_scale_and_battery.png", width = 9.2, height = 5.5)

# ==============================================================================
# fig05: Income Group x Ownership Price Gap (Q7 & Q9)
# ==============================================================================
q9_summary <- df |>
  filter(!is.na(income_band), !is.na(ownership_label)) |>
  group_by(income_band, ownership_label) |>
  summarise(
    med_ppw = median(price_per_watt, na.rm = TRUE),
    p25_ppw = quantile(price_per_watt, 0.25, na.rm = TRUE),
    p75_ppw = quantile(price_per_watt, 0.75, na.rm = TRUE),
    .groups = "drop"
  )

fig05 <- ggplot(q9_summary, aes(x = income_band, y = med_ppw, color = ownership_label)) +
  geom_hline(yintercept = 4.50, linetype = "dashed", color = PAL_NEUTRAL, linewidth = 0.6) +
  geom_linerange(
    aes(ymin = p25_ppw, ymax = p75_ppw),
    position = position_dodge(width = 0.45), linewidth = 1.1, alpha = 0.7
  ) +
  geom_point(position = position_dodge(width = 0.45), size = 3.5) +
  geom_label(
    aes(label = sprintf("$%.2f", med_ppw)),
    position = position_dodge(width = 0.45),
    vjust = -0.6, size = 3.0, fontface = "bold",
    fill = "white", label.size = 0, label.padding = unit(0.12, "lines"),
    show.legend = FALSE
  ) +
  scale_color_manual(values = PAL_OWNERSHIP, name = "Ownership Model") +
  scale_y_continuous(labels = dollar_format(accuracy = 0.5), limits = c(2.8, 6.2)) +
  labs(
    title    = "Low-Income Tracts Pay Higher Unit Prices, and TPO Exceeds Host-Owned in Every Band",
    subtitle = "Median $/W DC (points) with IQR (vertical bars) by census tract relative income and ownership model; dashed line = $4.50/W high-cost threshold",
    x        = "Census Tract Median Income Relative to County Median",
    y        = "Installed Price per Watt ($/W DC)",
    caption  = SOLAR_CAPTION
  ) +
  theme_solar()

save_solar_fig(fig05, "fig05_income_tpo_gap.png", width = 9.2, height = 5.5)

# ==============================================================================
# fig06: Low-Income Installation Share & Battery Adoption Trajectory (Q11)
# ==============================================================================
# Denominator matches the q11 table: ALL installations in the year, including
# rows with missing tract income, so figure shares equal table shares.
q11_year_totals <- df |>
  count(install_year, name = "n_year_total")

q11_annual <- df |>
  filter(!is.na(income_band)) |>
  group_by(install_year, income_band) |>
  summarise(
    n_band   = n(),
    pct_batt = mean(has_battery == 1L, na.rm = TRUE) * 100,
    .groups  = "drop"
  ) |>
  left_join(q11_year_totals, by = "install_year") |>
  mutate(pct_share = n_band / n_year_total * 100) |>
  select(-n_year_total)

q11_long <- bind_rows(
  q11_annual |>
    transmute(
      install_year, income_band,
      panel = "A. Share of Annual CA Residential Installations (%)",
      val = pct_share
    ),
  q11_annual |>
    transmute(
      install_year, income_band,
      panel = "B. Annual Battery Storage Pairing Rate (%)",
      val = pct_batt
    )
)

fig06 <- ggplot(q11_long, aes(x = install_year, y = val, color = income_band)) +
  geom_vline(xintercept = 2023, linetype = "dashed", color = PAL_NEUTRAL, linewidth = 0.7) +
  geom_line(linewidth = 1.05) +
  geom_point(size = 1.8) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = PAL_INCOME, name = "Tract Income Band") +
  scale_x_continuous(breaks = seq(2010, 2025, 2)) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Low-Income Solar Share Doubled Since 2010 and Overtook High-Income Battery Adoption in 2024",
    subtitle = "Annual installation share and battery pairing rate by census tract income band (dashed line = 2023 NEM 3.0)",
    x        = "Installation Year",
    y        = NULL,
    caption  = SOLAR_CAPTION
  ) +
  theme_solar()

save_solar_fig(fig06, "fig06_equity_trajectory.png", width = 9.5, height = 6.8)

cat("\nAll 5 Part 7 figures (fig02 - fig06) generated successfully!\n")
