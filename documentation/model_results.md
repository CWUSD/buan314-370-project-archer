# Part 8 Model Results

## Models and predictors (Prompt 8.1)

Prediction moment: a residential solar financing program manager reviewing
an application, before any funding decision. Both models use the same five
predictors, all known at application: PV system size (kW DC), battery
pairing, third-party ownership, census tract income band (reference:
> 120% of county median), and post-NEM 3.0 era (2023 or later). Expected
directions recorded before fitting: battery +, third-party +, system size
-, low-income bands above the high-income baseline, post-NEM 3.0 +.
Excluded: total installed price (numerator of the target) and battery
capacity (overlaps battery pairing).

Rows: 1,870,496 processed; 1,686 missing third-party ownership; 142,795 missing tract income; 129 missing both; 1,726,144 rows fitted.

## OLS: price per watt (Prompt 8.2)

Fitted equation: price_per_watt ($/W DC) = 4.7696 -0.0827 x PV system size (kW DC) +1.4312 x With battery (1 = yes) -0.0767 x Third-party owned (1 = yes) +0.2423 x Income < 80% (vs > 120%) +0.1469 x Income 80% to 100% (vs > 120%) +0.0849 x Income 100% to 120% (vs > 120%) +0.0033 x Post-NEM 3.0, 2023+ (1 = yes)

| Term | Estimate | Std. error | t | p |
| :--- | ---: | ---: | ---: | ---: |
| Intercept | 4.7696 | 0.0033 | 1455.4 | <0.001 |
| PV system size (kW DC) | -0.0827 | 0.0004 | -236.0 | <0.001 |
| With battery (1 = yes) | 1.4312 | 0.0040 | 356.2 | <0.001 |
| Third-party owned (1 = yes) | -0.0767 | 0.0028 | -27.5 | <0.001 |
| Income < 80% (vs > 120%) | 0.2423 | 0.0040 | 61.2 | <0.001 |
| Income 80% to 100% (vs > 120%) | 0.1469 | 0.0033 | 43.9 | <0.001 |
| Income 100% to 120% (vs > 120%) | 0.0849 | 0.0039 | 21.6 | <0.001 |
| Post-NEM 3.0, 2023+ (1 = yes) | 0.0033 | 0.0031 | 1.0 | 0.296 |

R-squared = 0.1028. RMSE = $1.704/W. Rows fitted: 1,726,144. Figures: fig07 (predicted vs actual), fig08 (errors vs predicted).

Hand check (three rows recomputed from the equation):

- Row 1: size 5.38 kW, battery 0, TPO 0, > 120% (High Income), post-NEM 0 -> hand 4.3249, script 4.3249, actual 6.3256
- Row 2: size 16.20 kW, battery 0, TPO 0, > 120% (High Income), post-NEM 0 -> hand 3.4292, script 3.4292, actual 7.2840
- Row 3: size 3.68 kW, battery 0, TPO 0, 80% to 100%, post-NEM 0 -> hand 4.6120, script 4.6120, actual 8.0340

## Linear probability model: high cost (Prompt 8.3)

Fitted equation: P(high cost) = 0.4482 -0.0160 x PV system size (kW DC) +0.3235 x With battery (1 = yes) +0.1243 x Third-party owned (1 = yes) +0.0669 x Income < 80% (vs > 120%) +0.0403 x Income 80% to 100% (vs > 120%) +0.0212 x Income 100% to 120% (vs > 120%) -0.0560 x Post-NEM 3.0, 2023+ (1 = yes)

| Term | Estimate | Std. error | t | p |
| :--- | ---: | ---: | ---: | ---: |
| Intercept | 0.4482 | 0.0009 | 490.6 | <0.001 |
| PV system size (kW DC) | -0.0160 | 0.0001 | -163.8 | <0.001 |
| With battery (1 = yes) | 0.3235 | 0.0011 | 288.8 | <0.001 |
| Third-party owned (1 = yes) | 0.1243 | 0.0008 | 160.1 | <0.001 |
| Income < 80% (vs > 120%) | 0.0669 | 0.0011 | 60.6 | <0.001 |
| Income 80% to 100% (vs > 120%) | 0.0403 | 0.0009 | 43.2 | <0.001 |
| Income 100% to 120% (vs > 120%) | 0.0212 | 0.0011 | 19.4 | <0.001 |
| Post-NEM 3.0, 2023+ (1 = yes) | -0.0560 | 0.0009 | -63.9 | <0.001 |

R-squared = 0.0816. Predicted probabilities range from -1.203 to 0.929; 2,958 (0.17%) fall below 0 and 0 (0.00%) above 1.

| Actual \ Predicted | Not high cost | High cost |
| :--- | ---: | ---: |
| Not high cost (0) | 790,847 | 184,637 |
| High cost (1) | 449,355 | 301,305 |

Share classified correctly at the 0.5 cutoff: 0.6327. Always guessing the more common category (not high cost): 0.5651.
Verification: mean of actual high-cost indicator = 0.434877; mean of predicted probabilities = 0.434877.

Figure: fig09 (predicted probability by actual class).

## Scenario predictions (Prompt 8.4)

| Case | Predicted $/W | Predicted P(high cost) | Beyond data range? |
| :--- | ---: | ---: | :--- |
| Low-income, 5 kW, solar-only, host-owned, 2025 | 4.601 | 0.379 | No |
| Low-income, 5 kW, with battery, third-party owned, 2025 | 5.956 | 0.827 | No |
| High-income, 10 kW, solar-only, host-owned, 2025 | 3.945 | 0.232 | No |

Scenario 1 LPM by hand: 0.4482 + (-0.0160 x 5) + 0.0669 (low-income band) + -0.0560 (post-NEM 3.0) = 0.3790 probability.
Scenario 1 by hand: 4.7696 + (-0.0827 x 5) + 0.2423 (low-income band) + 0.0033 (post-NEM 3.0) = 4.6015 $/W.

## Interpretation (mine)

[Write one sentence per slope for each model here, in your own words:
OLS slopes in $/W per unit; LPM slopes in percentage points of probability;
each sentence holds the other predictors fixed; association language only;
note that fit was measured on the same rows used to fit.]

