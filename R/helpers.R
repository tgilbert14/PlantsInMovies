# R/helpers.R
# ------------------------------------------------------------------------------
# Small pieces shared by the three figures and the app.
# ------------------------------------------------------------------------------

# Colours used on the page and in the figures.
PAPER <- "#F6F1E7"  # page background
CARD  <- "#FFFDF8"  # card and figure background
INK   <- "#17231F"  # text
MUTED <- "#5C6B63"  # axis text and notes
RULE  <- "#DCD2BD"  # borders and grid lines
TEAL  <- "#0C3B36"  # links and buttons

# 1234 -> "1,234"
format_count <- function(x) format(x, big.mark = ",", trim = TRUE)

# "Arrakis" -> "Dune"
film_of <- function(worlds) {
  vapply(worlds, function(world) WORLDS[[world]]$film, character(1), USE.NAMES = FALSE)
}

# "Arizona", "New Mexico" -> "arizona-new-mexico", for download file names.
file_slug <- function(states) {
  slug <- paste(gsub("[^a-z]+", "-", tolower(head(states, 3))), collapse = "-")
  if (length(states) > 3) paste0(slug, "-and-", length(states) - 3, "-more") else slug
}

# One ggplot2 theme for every figure.
theme_plants <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.background = element_rect(fill = CARD, colour = NA),
      panel.grid.major.y = element_blank(),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_line(colour = RULE, linewidth = 0.3),
      panel.spacing = grid::unit(18, "pt"),
      axis.text = element_text(colour = MUTED),
      axis.text.y = element_text(colour = INK),
      axis.title.x = element_text(colour = MUTED, size = 11, margin = margin(t = 8)),
      strip.text = element_text(colour = INK, face = "bold", hjust = 0, lineheight = 0.95),
      legend.text = element_text(colour = INK, size = 10),
      plot.margin = margin(8, 12, 8, 8)
    )
}

# Turn a ggplot into an interactive ggiraph figure with hover tooltips.
as_interactive <- function(plot, width = 9, height = 4) {
  girafe(
    ggobj = plot, width_svg = width, height_svg = height,
    options = list(
      opts_sizing(rescale = TRUE),
      opts_toolbar(saveaspng = FALSE),
      opts_selection(type = "none"),
      opts_hover(css = "stroke:#17231F;stroke-width:1px;"),
      opts_tooltip(css = paste0(
        "background:#FFFDF8;color:#17231F;border:1px solid #DCD2BD;",
        "border-radius:6px;padding:8px 10px;font:13px system-ui,sans-serif;"
      ))
    )
  )
}

# A figure to show when no state is chosen.
empty_chart <- function(message = "Choose at least one state.") {
  ggplot() +
    annotate("text", x = 0, y = 0, label = message, colour = MUTED, size = 4.5) +
    theme_void() +
    theme(plot.background = element_rect(fill = CARD, colour = NA))
}

# The fold under each figure that shows the R code that made it.
code_fold <- function(file, makes, uses) {
  tags$details(
    class = "fold",
    tags$summary("How this data is processed (R code)"),
    tags$p(tags$strong("What it makes: "), makes),
    tags$p(tags$strong("Data it uses: "), uses),
    tags$pre(paste(readLines(file, warn = FALSE), collapse = "\n"))
  )
}

# The fold under each figure that shows its numbers as a table.
table_fold <- function(output_id) {
  tags$details(
    class = "fold",
    tags$summary("Data table"),
    div(class = "table-scroll", tableOutput(output_id))
  )
}
