library(ggplot2)
library(scales)

PAL_PRIMARY   <- "#0072B2"
PAL_ACCENT    <- "#D55E00"
PAL_SECONDARY <- "#009E73"
PAL_AMBER     <- "#E69F00"
PAL_PURPLE    <- "#CC79A7"
PAL_NEUTRAL   <- "#6B7280"
PAL_DARK      <- "#1F2937"

PAL_OWNERSHIP <- c("Host-Owned" = "#0072B2", "Third-Party Owned" = "#D55E00")
PAL_BATTERY   <- c("Solar-Only" = "#0072B2", "With Battery" = "#D55E00")
PAL_INCOME    <- c("<80% (Low-Income)" = "#D55E00", "80-100%" = "#E69F00", "100-120%" = "#56B4E9", ">120% (High-Income)" = "#0072B2")

SOLAR_CAPTION <- "Source: LBNL Tracking the Sun (28-Jul-2026 release) | CA Residential PV (2010-2025, n = 1,870,496)"

theme_solar <- function(base_size = 11, base_family = "") {
  theme_minimal(base_size = base_size, base_family = base_family) +
    theme(
      plot.title            = element_text(face = "bold", size = base_size + 2.5, color = PAL_DARK, margin = margin(b = 4)),
      plot.subtitle         = element_text(size = base_size - 0.5, color = "#4B5563", margin = margin(b = 10)),
      plot.caption          = element_text(size = base_size - 2.5, color = PAL_NEUTRAL, hjust = 0, margin = margin(t = 10)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      axis.title            = element_text(face = "bold", size = base_size - 0.5, color = PAL_DARK),
      axis.text             = element_text(size = base_size - 1, color = "#374151"),
      axis.line.x           = element_line(color = "#D1D5DB", linewidth = 0.5),
      panel.grid.major.y    = element_line(color = "#E5E7EB", linewidth = 0.4),
      panel.grid.major.x    = element_blank(),
      panel.grid.minor      = element_blank(),
      legend.position       = "top",
      legend.justification  = "left",
      legend.title          = element_text(face = "bold", size = base_size - 1, color = PAL_DARK),
      legend.text           = element_text(size = base_size - 1, color = "#374151"),
      strip.text            = element_text(face = "bold", size = base_size - 0.5, color = PAL_DARK),
      strip.background      = element_rect(fill = "#F3F4F6", color = NA),
      plot.margin           = margin(12, 16, 12, 12),
      plot.background       = element_rect(fill = "white", color = NA),
      panel.background      = element_rect(fill = "white", color = NA)
    )
}

save_solar_fig <- function(plot, filename, width = 9, height = 5.5, dpi = 300) {
  out_dir <- "output/figures"
  if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
  out_path <- file.path(out_dir, filename)
  ggsave(filename = out_path, plot = plot, width = width, height = height, dpi = dpi, bg = "white")
  cat(sprintf("Saved figure: %s (%.1f x %.1f in, %d dpi)\n", out_path, width, height, dpi))
}
