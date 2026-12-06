# ==============================================================================
# Script: scripts/08_models.R
# Purpose: Part 8 - OLS for price per watt and linear probability model for
#          high cost (> $4.50/W), fitted on all complete rows of processed data
# Author: Cecilia Archer (BUAN 314-370)
# ==============================================================================
# Predictors chosen 2026-12-06 (Prompt 8.1), expected directions recorded
# before fitting:
#   has_battery       (+) battery pairing adds cost (r = 0.24; median +$0.950/W)
#   tpo_bin           (+) third-party ownership bundles financing (median +$0.40/W)
#   PV_system_size_DC (-) scale economies lower unit cost (r = -0.15)
#   income_band       low-income bands above the >120% baseline (Q7 gradient)
#   post_nem3         (+) prices rebounded after NEM 3.0 (Q3)
# Excluded: total_installed_price (numerator of price_per_watt, leakage);
# battery_rated_capacity_kWh (overlaps has_battery).

library(tidyverse)
source("scripts/07_theme_and_palette.R")

df <- readRDS("data/processed/ca_res_solar_2010_2025_clean.rds") |>
  mutate(
    income_band = case_when(
      is.na(rel_tract_income)  ~ "Missing Income",
      rel_tract_income < 0.80  ~ "< 80% (Low Income)",
      rel_tract_income <= 1.00 ~ "80% to 100%",
      rel_tract_income <= 1.20 ~ "100% to 120%",
      rel_tract_income > 1.20  ~ "> 120% (High Income)"
    ),
    post_nem3 = as.integer(install_year >= 2023L)
  )

# --- Rows left out for missing values -----------------------------------------
n_total      <- nrow(df)
n_miss_tpo   <- sum(is.na(df$tpo_bin))
n_miss_inc   <- sum(df$income_band == "Missing Income")
n_miss_both  <- sum(is.na(df$tpo_bin) & df$income_band == "Missing Income")

df_model <- df |>
  filter(!is.na(tpo_bin), income_band != "Missing Income") |>
  mutate(income_band = factor(income_band,
                              levels = c("> 120% (High Income)", "< 80% (Low Income)",
                                         "80% to 100%", "100% to 120%")))

n_model <- nrow(df_model)
cat(sprintf("Rows: %s total; missing tpo_bin %s; missing income %s; both %s; model rows %s\n",
            format(n_total, big.mark = ","), format(n_miss_tpo, big.mark = ","),
            format(n_miss_inc, big.mark = ","), format(n_miss_both, big.mark = ","),
            format(n_model, big.mark = ",")))

# --- Helpers -------------------------------------------------------------------
term_labels <- c(
  "(Intercept)"                        = "Intercept",
  "PV_system_size_DC"                  = "PV system size (kW DC)",
  "has_battery"                        = "With battery (1 = yes)",
  "tpo_bin"                            = "Third-party owned (1 = yes)",
  "income_band< 80% (Low Income)"      = "Income < 80% (vs > 120%)",
  "income_band80% to 100%"             = "Income 80% to 100% (vs > 120%)",
  "income_band100% to 120%"            = "Income 100% to 120% (vs > 120%)",
  "post_nem3"                          = "Post-NEM 3.0, 2023+ (1 = yes)"
)

estimates_table <- function(model) {
  co <- summary(model)$coefficients
  tibble(term = rownames(co),
         label = term_labels[rownames(co)],
         estimate = co[, "Estimate"],
         std_error = co[, "Std. Error"],
         t_stat = co[, "t value"],
         p_value = co[, "Pr(>|t|)"])
}

fitted_equation <- function(model, lhs) {
  b <- coef(model)
  pieces <- sprintf("%+.4f x %s", b[-1], term_labels[names(b)[-1]])
  paste0(lhs, " = ", sprintf("%.4f", b[1]), " ", paste(pieces, collapse = " "))
}

# --- OLS: price per watt --------------------------------------------------------
ols <- lm(price_per_watt ~ PV_system_size_DC + has_battery + tpo_bin +
            income_band + post_nem3, data = df_model)

ols_tab <- estimates_table(ols)
write_csv(ols_tab, "output/tables/m01_ols_estimates.csv")

ols_r2   <- summary(ols)$r.squared
ols_rmse <- sqrt(mean(residuals(ols)^2))
ols_eq   <- fitted_equation(ols, "price_per_watt ($/W DC)")
cat("\nOLS fitted equation:\n", ols_eq, "\n")
cat(sprintf("OLS R-squared = %.4f; RMSE = $%.3f/W; n = %s\n",
            ols_r2, ols_rmse, format(n_model, big.mark = ",")))

# Hand check: three rows recomputed from the equation (Prompt 8.2 verify)
b <- coef(ols)
hand_rows <- df_model |> slice(1:3)
hand_pred <- b["(Intercept)"] +
  b["PV_system_size_DC"] * hand_rows$PV_system_size_DC +
  b["has_battery"] * hand_rows$has_battery +
  b["tpo_bin"] * hand_rows$tpo_bin +
  ifelse(hand_rows$income_band == "< 80% (Low Income)", b["income_band< 80% (Low Income)"], 0) +
  ifelse(hand_rows$income_band == "80% to 100%", b["income_band80% to 100%"], 0) +
  ifelse(hand_rows$income_band == "100% to 120%", b["income_band100% to 120%"], 0) +
  b["post_nem3"] * hand_rows$post_nem3
hand_check <- tibble(
  PV_system_size_DC = hand_rows$PV_system_size_DC,
  has_battery = hand_rows$has_battery,
  tpo_bin = hand_rows$tpo_bin,
  income_band = as.character(hand_rows$income_band),
  post_nem3 = hand_rows$post_nem3,
  hand_prediction = as.numeric(hand_pred),
  script_prediction = as.numeric(predict(ols, newdata = hand_rows)),
  actual = hand_rows$price_per_watt
)
stopifnot(all(abs(hand_check$hand_prediction - hand_check$script_prediction) < 1e-8))
print(hand_check)

# --- Linear probability model: high cost ---------------------------------------
lpm <- lm(high_cost_bin ~ PV_system_size_DC + has_battery + tpo_bin +
            income_band + post_nem3, data = df_model)

lpm_tab <- estimates_table(lpm)
write_csv(lpm_tab, "output/tables/m02_lpm_estimates.csv")

lpm_r2    <- summary(lpm)$r.squared
lpm_eq    <- fitted_equation(lpm, "P(high cost)")
fitted_p  <- as.numeric(fitted(lpm))
n_below0  <- sum(fitted_p < 0)
n_above1  <- sum(fitted_p > 1)
pred_yes  <- fitted_p >= 0.5
conf_tab  <- table(Actual = df_model$high_cost_bin, Predicted = as.integer(pred_yes))
accuracy  <- mean(pred_yes == (df_model$high_cost_bin == 1L))
baseline  <- max(mean(df_model$high_cost_bin == 0L), mean(df_model$high_cost_bin == 1L))
mean_check <- c(mean_actual = mean(df_model$high_cost_bin), mean_fitted = mean(fitted_p))

cat("\nLPM fitted equation:\n", lpm_eq, "\n")
cat(sprintf("LPM R-squared = %.4f; fitted range [%.3f, %.3f]; below 0: %s (%.2f%%); above 1: %s (%.2f%%)\n",
            lpm_r2, min(fitted_p), max(fitted_p),
            format(n_below0, big.mark = ","), 100 * n_below0 / n_model,
            format(n_above1, big.mark = ","), 100 * n_above1 / n_model))
print(conf_tab)
cat(sprintf("Accuracy at 0.5 cutoff = %.4f; always-guess-majority = %.4f\n", accuracy, baseline))
cat(sprintf("Mean actual = %.6f; mean fitted = %.6f (should match)\n",
            mean_check[1], mean_check[2]))

# --- Figures ---------------------------------------------------------------------
set.seed(314)
plot_idx <- sample(n_model, 20000)
plot_df <- tibble(actual = df_model$price_per_watt[plot_idx],
                  fitted = as.numeric(fitted(ols))[plot_idx]) |>
  mutate(residual = actual - fitted)

fig07 <- ggplot(plot_df, aes(x = fitted, y = actual)) +
  geom_point(alpha = 0.12, size = 0.6, color = PAL_PRIMARY) +
  geom_abline(slope = 1, intercept = 0, color = PAL_ACCENT, linewidth = 0.9) +
  coord_cartesian(xlim = c(2, 8), ylim = c(0, 15)) +
  coord_cartesian(xlim = c(2, 8), ylim = c(0, 15)) +
  labs(title = "OLS Predictions Rise With Actual Prices but Scatter Widely",
       subtitle = sprintf("Random sample of 20,000 of %s fitted rows; R-squared = %.3f, RMSE = $%.2f/W",
                          format(n_model, big.mark = ","), ols_r2, ols_rmse),
       x = "Predicted price per watt ($/W DC)", y = "Actual price per watt ($/W DC)",
       caption = SOLAR_CAPTION) +
  theme_solar()
save_solar_fig(fig07, "fig07_ols_predicted_vs_actual.png", width = 8.5, height = 5.5)

fig08 <- ggplot(plot_df, aes(x = fitted, y = residual)) +
  geom_point(alpha = 0.12, size = 0.6, color = PAL_PRIMARY) +
  geom_hline(yintercept = 0, color = PAL_ACCENT, linewidth = 0.9) +
  coord_cartesian(xlim = c(2, 8), ylim = c(-5, 10)) +
  coord_cartesian(xlim = c(2, 8), ylim = c(-5, 10)) +
  labs(title = "Prediction Errors Center on Zero With Wider Spread at High Prices",
       subtitle = sprintf("Residuals (actual minus predicted) for the same 20,000-row sample; RMSE = $%.2f/W", ols_rmse),
       x = "Predicted price per watt ($/W DC)", y = "Prediction error ($/W DC)",
       caption = SOLAR_CAPTION) +
  theme_solar()
save_solar_fig(fig08, "fig08_ols_residuals.png", width = 8.5, height = 5.5)

lpm_plot_df <- tibble(fitted_p = fitted_p,
                      actual = ifelse(df_model$high_cost_bin == 1L,
                                      "Actual high cost (1)", "Actual not high cost (0)"))
fig09 <- ggplot(lpm_plot_df, aes(x = fitted_p, fill = actual, color = actual)) +
  geom_density(alpha = 0.45, linewidth = 0.8) +
  geom_vline(xintercept = c(0, 1), linetype = "dashed", color = PAL_NEUTRAL) +
  geom_vline(xintercept = 0.5, linetype = "dotted", color = PAL_DARK) +
  scale_fill_manual(values = c("Actual high cost (1)" = PAL_ACCENT,
                               "Actual not high cost (0)" = PAL_PRIMARY), name = NULL) +
  scale_color_manual(values = c("Actual high cost (1)" = PAL_ACCENT,
                                "Actual not high cost (0)" = PAL_PRIMARY), name = NULL) +
  labs(title = "Predicted High-Cost Probability Runs Higher for Actual High-Cost Systems",
       subtitle = sprintf("Linear probability model; dashed lines at 0 and 1, dotted cutoff at 0.5; %.2f%% of predictions fall outside [0, 1]",
                          100 * (n_below0 + n_above1) / n_model),
       x = "Predicted probability of high cost", y = "Density",
       caption = SOLAR_CAPTION) +
  theme_solar()
save_solar_fig(fig09, "fig09_lpm_probability_by_actual.png", width = 8.5, height = 5.5)

# --- Scenario predictions (Prompt 8.4) -------------------------------------------
scenarios <- tibble(
  case = c("Low-income, 5 kW, solar-only, host-owned, 2025",
           "Low-income, 5 kW, with battery, third-party owned, 2025",
           "High-income, 10 kW, solar-only, host-owned, 2025"),
  PV_system_size_DC = c(5, 5, 10),
  has_battery = c(0L, 1L, 0L),
  tpo_bin = c(0L, 1L, 0L),
  income_band = factor(c("< 80% (Low Income)", "< 80% (Low Income)",
                         "> 120% (High Income)"),
                       levels = levels(df_model$income_band)),
  post_nem3 = c(1L, 1L, 1L)
)
size_range <- range(df_model$PV_system_size_DC)
scenarios <- scenarios |>
  mutate(predicted_ppw = as.numeric(predict(ols, newdata = scenarios)),
         predicted_prob_high_cost = as.numeric(predict(lpm, newdata = scenarios)),
         beyond_data = PV_system_size_DC < size_range[1] | PV_system_size_DC > size_range[2])
write_csv(scenarios, "output/tables/m03_scenario_predictions.csv")
print(scenarios)

# One scenario worked by hand (Prompt 8.4 verify)
s1 <- scenarios[1, ]
s1_hand <- b["(Intercept)"] + b["PV_system_size_DC"] * s1$PV_system_size_DC +
  b["income_band< 80% (Low Income)"] + b["post_nem3"] * s1$post_nem3
b_lpm <- coef(lpm)
s1_lpm_hand <- b_lpm["(Intercept)"] + b_lpm["PV_system_size_DC"] * s1$PV_system_size_DC +
  b_lpm["income_band< 80% (Low Income)"] + b_lpm["post_nem3"] * s1$post_nem3
stopifnot(abs(s1_lpm_hand - s1$predicted_prob_high_cost) < 1e-8)
cat(sprintf("Scenario 1 LPM hand check: %.4f + (%.4f x 5) + %.4f + %.4f = %.4f (script: %.4f)\n",
            b_lpm["(Intercept)"], b_lpm["PV_system_size_DC"],
            b_lpm["income_band< 80% (Low Income)"], b_lpm["post_nem3"],
            s1_lpm_hand, s1$predicted_prob_high_cost))
b_lpm <- coef(lpm)
s1_lpm_hand <- b_lpm["(Intercept)"] + b_lpm["PV_system_size_DC"] * s1$PV_system_size_DC +
  b_lpm["income_band< 80% (Low Income)"] + b_lpm["post_nem3"] * s1$post_nem3
stopifnot(abs(s1_lpm_hand - s1$predicted_prob_high_cost) < 1e-8)
            b_lpm["(Intercept)"], b_lpm["PV_system_size_DC"],
            b_lpm["income_band< 80% (Low Income)"], b_lpm["post_nem3"],
            s1_lpm_hand, s1$predicted_prob_high_cost))
cat(sprintf("Scenario 1 hand check: %.4f + (%.4f x 5) + %.4f + %.4f = %.4f (script: %.4f)\n",
            b["(Intercept)"], b["PV_system_size_DC"],
            b["income_band< 80% (Low Income)"], b["post_nem3"],
            s1_hand, s1$predicted_ppw))

# --- Results document --------------------------------------------------------------
fmt_tab <- function(tab) {
  rows <- sprintf("| %s | %.4f | %.4f | %.1f | %s |", tab$label, tab$estimate,
                  tab$std_error, tab$t_stat,
                  ifelse(tab$p_value < 0.001, "<0.001", sprintf("%.3f", tab$p_value)))
  c("| Term | Estimate | Std. error | t | p |", "| :--- | ---: | ---: | ---: | ---: |", rows)
}

results_md <- c(
  "# Part 8 Model Results",
  "",
  "## Models and predictors (Prompt 8.1)",
  "",
  "Prediction moment: a residential solar financing program manager reviewing",
  "an application, before any funding decision. Both models use the same five",
  "predictors, all known at application: PV system size (kW DC), battery",
  "pairing, third-party ownership, census tract income band (reference:",
  "> 120% of county median), and post-NEM 3.0 era (2023 or later). Expected",
  "directions recorded before fitting: battery +, third-party +, system size",
  "-, low-income bands above the high-income baseline, post-NEM 3.0 +.",
  "Excluded: total installed price (numerator of the target) and battery",
  "capacity (overlaps battery pairing).",
  "",
  sprintf("Rows: %s processed; %s missing third-party ownership; %s missing tract income; %s missing both; %s rows fitted.",
          format(n_total, big.mark = ","), format(n_miss_tpo, big.mark = ","),
          format(n_miss_inc, big.mark = ","), format(n_miss_both, big.mark = ","),
          format(n_model, big.mark = ",")),
  "",
  "## OLS: price per watt (Prompt 8.2)",
  "",
  paste0("Fitted equation: ", ols_eq),
  "",
  fmt_tab(ols_tab),
  "",
  sprintf("R-squared = %.4f. RMSE = $%.3f/W. Rows fitted: %s. Figures: fig07 (predicted vs actual), fig08 (errors vs predicted).",
          ols_r2, ols_rmse, format(n_model, big.mark = ",")),
  "",
  "Hand check (three rows recomputed from the equation):",
  "",
  sprintf("- Row 1: size %.2f kW, battery %d, TPO %d, %s, post-NEM %d -> hand %.4f, script %.4f, actual %.4f",
          hand_check$PV_system_size_DC[1], hand_check$has_battery[1], hand_check$tpo_bin[1],
          hand_check$income_band[1], hand_check$post_nem3[1],
          hand_check$hand_prediction[1], hand_check$script_prediction[1], hand_check$actual[1]),
  sprintf("- Row 2: size %.2f kW, battery %d, TPO %d, %s, post-NEM %d -> hand %.4f, script %.4f, actual %.4f",
          hand_check$PV_system_size_DC[2], hand_check$has_battery[2], hand_check$tpo_bin[2],
          hand_check$income_band[2], hand_check$post_nem3[2],
          hand_check$hand_prediction[2], hand_check$script_prediction[2], hand_check$actual[2]),
  sprintf("- Row 3: size %.2f kW, battery %d, TPO %d, %s, post-NEM %d -> hand %.4f, script %.4f, actual %.4f",
          hand_check$PV_system_size_DC[3], hand_check$has_battery[3], hand_check$tpo_bin[3],
          hand_check$income_band[3], hand_check$post_nem3[3],
          hand_check$hand_prediction[3], hand_check$script_prediction[3], hand_check$actual[3]),
  "",
  "## Linear probability model: high cost (Prompt 8.3)",
  "",
  paste0("Fitted equation: ", lpm_eq),
  "",
  fmt_tab(lpm_tab),
  "",
  sprintf("R-squared = %.4f. Predicted probabilities range from %.3f to %.3f; %s (%.2f%%) fall below 0 and %s (%.2f%%) above 1.",
          lpm_r2, min(fitted_p), max(fitted_p),
          format(n_below0, big.mark = ","), 100 * n_below0 / n_model,
          format(n_above1, big.mark = ","), 100 * n_above1 / n_model),
  "",
  "| Actual \\ Predicted | Not high cost | High cost |",
  "| :--- | ---: | ---: |",
  sprintf("| Not high cost (0) | %s | %s |",
          format(conf_tab["0", "0"], big.mark = ","), format(conf_tab["0", "1"], big.mark = ",")),
  sprintf("| High cost (1) | %s | %s |",
          format(conf_tab["1", "0"], big.mark = ","), format(conf_tab["1", "1"], big.mark = ",")),
  "",
  sprintf("Share classified correctly at the 0.5 cutoff: %.4f. Always guessing the more common category (not high cost): %.4f.",
          accuracy, baseline),
  sprintf("Verification: mean of actual high-cost indicator = %.6f; mean of predicted probabilities = %.6f.",
          mean_check[1], mean_check[2]),
  "",
  "Figure: fig09 (predicted probability by actual class).",
  "",
  "## Scenario predictions (Prompt 8.4)",
  "",
  "| Case | Predicted $/W | Predicted P(high cost) | Beyond data range? |",
  "| :--- | ---: | ---: | :--- |",
  sprintf("| %s | %.3f | %.3f | %s |", scenarios$case, scenarios$predicted_ppw,
          scenarios$predicted_prob_high_cost, ifelse(scenarios$beyond_data, "Yes", "No")),
  "",
  sprintf("Scenario 1 LPM by hand: %.4f + (%.4f x 5) + %.4f (low-income band) + %.4f (post-NEM 3.0) = %.4f probability.",
          b_lpm["(Intercept)"], b_lpm["PV_system_size_DC"],
          b_lpm["income_band< 80% (Low Income)"], b_lpm["post_nem3"], s1_lpm_hand),
          b_lpm["(Intercept)"], b_lpm["PV_system_size_DC"],
          b_lpm["income_band< 80% (Low Income)"], b_lpm["post_nem3"], s1_lpm_hand),
  sprintf("Scenario 1 by hand: %.4f + (%.4f x 5) + %.4f (low-income band) + %.4f (post-NEM 3.0) = %.4f $/W.",
          b["(Intercept)"], b["PV_system_size_DC"],
          b["income_band< 80% (Low Income)"], b["post_nem3"], s1_hand),
  "",
  "## Interpretation (mine)",
  "",
  "[Write one sentence per slope for each model here, in your own words:",
  "OLS slopes in $/W per unit; LPM slopes in percentage points of probability;",
  "each sentence holds the other predictors fixed; association language only;",
  "note that fit was measured on the same rows used to fit.]",
  ""
)
writeLines(results_md, "documentation/model_results.md")
cat("\nSaved: output/tables/m01_ols_estimates.csv, m02_lpm_estimates.csv, m03_scenario_predictions.csv\n")
cat("Saved: documentation/model_results.md; figures fig07, fig08, fig09\n")
