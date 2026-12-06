# Interactive Plan for the HTML Report (Part 7.5)

Every figure in the LaTeX report appears in the HTML report, rebuilt in the
page's own CSS and JavaScript, never pasted in as an image. Colors come from
`output/palette.json`, exported by `scripts/07_theme_and_palette.R`, so a
category keeps its color in both reports. Each view below needs at most about
5,000 data points; where the processed data are larger, the plan uses a
precomputed summary and states what is lost.

Decision-maker: a residential solar financing program manager deciding which
installations to support under a fixed budget.

| Figure | Sub-question | HTML version | What the reader can do | What changes on screen | Data needed |
| :--- | :--- | :--- | :--- | :--- | :--- |
| fig01 Correlation heat map | Q13: which variables move with price per watt and high cost? | Interactive | Hover any cell to see the two variables, the Pearson r, and the pair count; click a row label to pin that variable's row | A tooltip follows the pointer; the pinned row stays highlighted while the reader scans it | The 15 x 15 correlation matrix from `output/tables/q13` (225 cells with pair counts). No loss: the matrix is already a summary |
| fig02 Price per watt distribution | Q1: what does the price distribution look like, and how much sits above $4.50/W? | Interactive (also the explorer, see below) | Move the high-cost threshold slider; switch the income band | The threshold line moves, the area above it recolors, and the summary numbers update | Precomputed histogram counts in $0.10 bins from $0.50 to $25.00, split by the four income bands plus all bands (about 1,225 bin counts), with each band's median and n. Loss: within-bin detail below $0.10 is not shown, which does not change any share by more than 0.1 percentage points |
| fig03 Price trend and NEM 3.0 battery surge | Q3: how did price, battery pairing, and third-party share move over time? | Interactive | Hover a year to read all three series at once; toggle each series on or off | A vertical guide line snaps to the hovered year with a readout box; toggled-off series fade out | The annual summary table behind Q3: 16 years x median price, IQR bounds, battery share, third-party share, and n (about 96 numbers). No loss |
| fig04 Scale economies and battery premium | Q4 and Q6: how does unit cost fall with system size, and what does a battery add? | Static | Read the labeled medians directly | Nothing changes; the two lines and their labels carry the comparison at a glance | The 6 size tiers x 2 battery groups summary (12 medians with IQR bounds) from Q4 and Q6. No loss |
| fig05 Income and ownership price gap | Q7 and Q9: do low-income tracts pay more, and does third-party ownership cost more in every band? | Interactive | Hover a point to see its median, IQR, and group n; toggle host-owned or third-party-owned to isolate one ownership model | The hovered point enlarges with a readout; the toggled-off group fades so the income gradient of one model can be read alone | The 4 income bands x 2 ownership models summary (8 medians with IQR bounds and n) from Q9. No loss |
| fig06 Equity trajectory | Q11: how did the low-income installation share and battery adoption move over time? | Interactive | Step through years with a play button or year slider; toggle income bands on or off | Both panels advance together to the selected year, with each band's share and battery rate labeled at the current year | The annual band summary behind Q11: 16 years x 4 bands x share, battery rate, and n (about 192 numbers). No loss |

## Explorer: high-cost threshold explorer (built on fig02)

- **Controls (two):** (1) income band selector with five choices (All bands,
  <80%, 80-100%, 100-120%, >120%), starting at All bands; (2) high-cost
  threshold slider from $3.50/W to $6.00/W in $0.05 steps, starting at $4.50/W.
- **Chart:** the price per watt histogram for the selected band, with the
  threshold line drawn at the slider value and the area above it shaded in
  the accent color.
- **Summary that updates:** share of installations above the threshold, the
  band median price per watt, and the band n.
- **Why it serves the decision-maker:** the program manager's budget rule
  turns on exactly these two choices, which income bands to target and where
  to set the high-cost cutoff, so the explorer lets the reader test both
  before Part 8 models the same cutoff.
- **Data:** the same binned counts as fig02; the share above any slider value
  is computed from cumulative bin counts, so no raw rows ship to the page.

## Why each interactive view earns its interaction

- fig01: 225 cells cannot each carry a readable label at page size, so hover
  is how the reader gets an exact r without a separate table.
- fig02 and the explorer: the $4.50/W cutoff is a policy choice, not a fact
  of nature, so letting the reader move it shows how sensitive the 43.47%
  headline is to that choice.
- fig03: three series over 16 years crowd a static label set; a hovered year
  readout gives exact values while toggles isolate the battery surge.
- fig05: the claim is "in every band", and toggling one ownership model off
  lets the reader verify the income gradient within each model separately.
- fig06: the finding is a crossing in 2024, and stepping through years makes
  the reader watch the low-income battery line pass the high-income line
  rather than take the title's word for it.

## Views that stay static, and why

- fig04 stays static: two labeled lines with six tiers are fully readable at
  a glance, and no reader question needs a hover or toggle to answer. Adding
  interaction here would decorate, not inform.

## Completeness check

All six report figures (fig01 to fig06) appear above with an HTML version.
Five are interactive (fig01, fig02, fig03, fig05, fig06), each with a stated
reason, which exceeds the minimum of three. The explorer is described with
its two controls, starting values, and updating summary. No report figure is
missing from this plan.