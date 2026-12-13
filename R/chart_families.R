# R/chart_families.R
# ------------------------------------------------------------------------------
# Figure 2: which plant families make up a state's count for one world.
# ------------------------------------------------------------------------------

# The table behind the figure: one row per state and family group.
# The largest families keep their own name. The rest are added together as
# "Other families" so the figure stays readable.
families_data <- function(states, chosen_world, family_counts, n_top = 5) {
  counts <- family_counts |>
    filter(world == chosen_world, state %in% states)

  # The largest families across the chosen states, biggest first.
  top_families <- counts |>
    count(family, wt = n, sort = TRUE) |>
    slice_head(n = n_top) |>
    pull(family)

  counts |>
    mutate(family = if_else(family %in% top_families, family, "Other families")) |>
    count(state, family, wt = n, name = "n") |>
    group_by(state) |>
    mutate(share = round(100 * n / sum(n), 1)) |>
    ungroup() |>
    mutate(family = factor(family, levels = c(top_families, "Other families")))
}

# The figure: one bar per state, split by family, drawn as shares of 100%.
#   narrow  TRUE draws fewer labels and a two-column legend, for narrow screens
families_chart <- function(data, chosen_world, narrow = FALSE) {
  families <- levels(data$family)
  n_named <- length(families) - 1

  # Shades of the world's colour for the named families, grey for the rest.
  shades <- colorRampPalette(c(WORLD_COLOURS[[chosen_world]], "#EFE7D6"))(n_named + 1)
  fills <- setNames(c(shades[seq_len(n_named)], "#C9C3B4"), families)

  # A segment gets a label only when it is wide enough to hold the text.
  label_from <- if (narrow) 14 else 7

  # Put the state with the most plants in this world at the top.
  state_order <- data |>
    count(state, wt = n, name = "total") |>
    arrange(total) |>
    pull(state)

  data <- data |>
    mutate(
      state = factor(state, levels = state_order),
      label = if_else(share >= label_from, paste0(round(share), "%"), ""),
      # White text on the darkest shade, dark text on the others.
      label_colour = if_else(as.integer(family) == 1, "white", INK),
      tooltip = paste0(
        "<b>", state, "</b> · ", family, "<br>",
        format_count(n), " plants<br>",
        share, "% of this state's ", chosen_world, " count"
      )
    )

  # group = family keeps the segments in the same order in every bar.
  ggplot(data, aes(x = share, y = state, fill = family, group = family)) +
    geom_col_interactive(
      aes(tooltip = tooltip, data_id = paste(state, family)),
      position = position_stack(reverse = TRUE), width = 0.7, colour = "white",
      linewidth = 0.3
    ) +
    geom_text(aes(label = label, colour = label_colour),
              position = position_stack(vjust = 0.5, reverse = TRUE), size = 3.2) +
    scale_fill_manual(values = fills, name = NULL,
                      guide = guide_legend(ncol = if (narrow) 2 else 3)) +
    scale_colour_identity() +
    scale_x_continuous(expand = expansion(mult = c(0, 0.02)),
                       labels = function(x) paste0(x, "%")) +
    labs(x = paste("Share of the state's", chosen_world, "count"), y = NULL) +
    theme_plants() +
    theme(legend.position = "top", legend.justification = "left")
}
