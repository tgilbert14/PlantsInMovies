# scripts/make_og_image.R
# ------------------------------------------------------------------------------
# Draws docs/og-image.png, the 1200 x 630 picture that shows when a link to the
# project is shared. It uses base R graphics only. From the project folder:
#
#   Rscript scripts/make_og_image.R
# ------------------------------------------------------------------------------

source("R/worlds.R")

png("docs/og-image.png", width = 1200, height = 630, res = 144)
par(mar = c(0, 0, 0, 0), bg = "#F6F1E7")
plot.new()
plot.window(xlim = c(0, 1200), ylim = c(0, 630), xaxs = "i", yaxs = "i")

text(70, 540, "DESERT DATA LABS", col = "#0C3B36", cex = 0.9, font = 2, adj = 0)
text(68, 440, "Plants in Movies", col = "#17231F", cex = 3.6, adj = 0, family = "serif")
text(70, 350, "Which US states have the plants of Arrakis,", col = "#5C6B63", cex = 1.2, adj = 0)
text(70, 312, "Middle-earth and Isla Nublar?", col = "#5C6B63", cex = 1.2, adj = 0)

# One labelled block per world, in the world's colour.
for (i in seq_along(WORLD_NAMES)) {
  left <- 70 + (i - 1) * 360
  rect(left, 90, left + 340, 200, col = "#FFFDF8", border = "#DCD2BD")
  rect(left, 194, left + 340, 200, col = WORLD_COLOURS[[i]], border = NA)
  text(left + 20, 155, WORLD_NAMES[i], col = "#17231F", cex = 1.5, adj = 0, family = "serif")
  text(left + 20, 118, WORLDS[[i]]$film, col = "#5C6B63", cex = 0.95, adj = 0)
}

invisible(dev.off())
message("Wrote docs/og-image.png")
