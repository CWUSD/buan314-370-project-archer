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
  pdf_path <- sub("\\.png$", ".pdf", out_path)
  ggsave(filename = pdf_path, plot = plot, width = width, height = height, bg = "white")
  cat(sprintf("Saved figure: %s (+ PDF) (%.1f x %.1f in, %d dpi)\n", out_path, width, height, dpi))
}

# Prompt 7.1 verification: export the palette for the HTML report and save a
# sample figure showing every category in its fixed color. The palette is the
# Okabe-Ito set, designed to stay distinguishable under the common forms of
# color-vision deficiency (deuteranopia, protanopia, tritanopia); the sample
# figure is the visual check that each category keeps its color.
save_palette_assets <- function() {
  palette_list <- list(
    primary = PAL_PRIMARY, accent = PAL_ACCENT, secondary = PAL_SECONDARY,
    amber = PAL_AMBER, purple = PAL_PURPLE, neutral = PAL_NEUTRAL, dark = PAL_DARK,
    ownership = as.list(PAL_OWNERSHIP), battery = as.list(PAL_BATTERY),
    income_band = as.list(PAL_INCOME)
  )
  json_txt <- paste0("{\n", paste(sprintf('  "%s": %s', names(palette_list),
                                          vapply(palette_list, function(x) if (is.list(x))
                                            paste0("{", paste(sprintf('"%s": "%s"', names(x), unlist(x)), collapse = ", "), "}")
                                            else sprintf('"%s"', x), character(1))), collapse = ",\n"), "\n}\n")
  writeLines(json_txt, "output/palette.json")
  
  swatches <- rbind(
    data.frame(group = "Ownership", category = names(PAL_OWNERSHIP), color = unname(PAL_OWNERSHIP)),
    data.frame(group = "Battery", category = names(PAL_BATTERY), color = unname(PAL_BATTERY)),
    data.frame(group = "Income band", category = names(PAL_INCOME), color = unname(PAL_INCOME))
  )
  swatches$category <- factor(swatches$category, levels = rev(unique(swatches$category)))
  sample_fig <- ggplot(swatches, aes(x = 1, y = category, fill = color)) +
    geom_tile(width = 0.6, height = 0.7) +
    geom_text(aes(x = 1.45, label = paste0(category, "  ", color)), hjust = 0, size = 3.5) +
    scale_fill_identity() +
    facet_wrap(~group, ncol = 1, scales = "free_y") +
    xlim(0.6, 3.2) +
    labs(title = "Project Palette: One Fixed Color per Category (Okabe-Ito)",
         subtitle = "Color-vision-deficiency-safe palette; the same category keeps its color in every figure",
         x = NULL, y = NULL, caption = SOLAR_CAPTION) +
    theme_solar() +
    theme(axis.text = element_blank(), axis.line.x = element_blank(),
          panel.grid.major.y = element_blank(), legend.position = "none")
  save_solar_fig(sample_fig, "fig00_palette_sample.png", width = 8, height = 5)
}
save_palette_assets()
