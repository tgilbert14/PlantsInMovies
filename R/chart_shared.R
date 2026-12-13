# R/chart_shared.R
# ------------------------------------------------------------------------------
# Figure 3: a chord diagram of the plants that places have in common.
# ------------------------------------------------------------------------------

# The table behind the figure: one row per link.
#   A world-to-state link counts the state's plants in that world's families.
#   A state-to-state link counts every plant the two states share.
shared_data <- function(states, world_counts, shared_counts) {
  world_links <- world_counts |>
    filter(state %in% states) |>
    transmute(from = world, to = state, n, link = "World to state")

  state_links <- shared_counts |>
    filter(state_a %in% states, state_b %in% states) |>
    transmute(from = state_a, to = state_b, n, link = "State to state")

  bind_rows(world_links, state_links)
}

# The figure. circlize draws with base R graphics, so this function draws
# straight to the current device and returns nothing.
shared_chart <- function(links) {
  par(bg = CARD, mar = c(1, 1, 1, 1))
  on.exit(circos.clear(), add = TRUE)

  # The worlds keep their colours. The states get shades of grey-green.
  states <- sort(setdiff(unique(c(links$from, links$to)), WORLD_NAMES))
  state_colours <- setNames(colorRampPalette(c("#B9C4B4", "#4F6B5D"))(length(states)), states)

  circos.par(gap.after = 4, canvas.xlim = c(-1.25, 1.25), canvas.ylim = c(-1.25, 1.25))
  chordDiagram(
    links[, c("from", "to", "n")],
    grid.col = c(WORLD_COLOURS, state_colours),
    transparency = 0.35,
    annotationTrack = "grid",
    preAllocateTracks = list(track.height = 0.12)
  )

  # Write each name outside its arc.
  circos.trackPlotRegion(track.index = 1, bg.border = NA, panel.fun = function(x, y) {
    circos.text(CELL_META$xcenter, CELL_META$ylim[1], CELL_META$sector.index,
                facing = "clockwise", niceFacing = TRUE, adj = c(0, 0.5),
                cex = 0.8, col = INK)
  })
}
