# R/chart_worlds.R
# ------------------------------------------------------------------------------
# Figure 1: how many plants from each movie world are on each state's list.
# ------------------------------------------------------------------------------

# The table behind the figure: one row for every chosen state and every world.
#   n      the number of plants on the state's list that belong to the world
#   share  n as a percentage of the world's national list
worlds_data <- function(states, world_counts, world_totals) {
  expand.grid(state = states, world = WORLD_NAMES, stringsAsFactors = FALSE) |>
    left_join(world_counts, by = c("state", "world")) |>
    left_join(world_totals, by = "world") |>
    mutate(
      n = coalesce(n, 0L),
      share = round(100 * n / n_national, 1)
    )
}

# The figure: one panel per world, one bar per state.
#   measure  "count" draws n, "share" draws the percentage
#   stacked  TRUE puts the panels in one column, for narrow screens
worlds_chart <- function(data, measure = "count", stacked = FALSE) {
  # Put the state with the most plants at the top of every panel.
  state_order <- data |>
    count(state, wt = n, name = "total") |>
    arrange(total) |>
    pull(state)

  data <- data |>
    mutate(
      state = factor(state, levels = state_order),
      panel = factor(
        paste0(world, "\n", film_of(world)),
        levels = paste0(WORLD_NAMES, "\n", film_of(WORLD_NAMES))
      ),
      value = if (measure == "share") share else n,
      label = if (measure == "share") paste0(share, "%") else format_count(n),
      tooltip = paste0(
        "<b>", state, "</b> · ", world, "<br>",
        format_count(n), " plants<br>",
        share, "% of the ", format_count(n_national), " on the national list"
      )
    )

  ggplot(data, aes(x = value, y = state, fill = world)) +
    geom_col_interactive(aes(tooltip = tooltip, data_id = paste(state, world)),
                         width = 0.7) +
    geom_text(aes(label = label), hjust = -0.15, size = 3.3, colour = INK) +
    facet_wrap(vars(panel), ncol = if (stacked) 1 else 3) +
    scale_fill_manual(values = WORLD_COLOURS, guide = "none") +
    scale_x_continuous(expand = expansion(mult = c(0, 0.22))) +
    labs(
      x = if (measure == "share") "Share of the national list (%)" else "Number of plants",
      y = NULL
    ) +
    theme_plants()
}
