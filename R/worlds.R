# R/worlds.R
# ------------------------------------------------------------------------------
# The three movie worlds and the plant families chosen for each one.
#
# This file is the single place where the worlds are defined. Two scripts read
# it, so they can never disagree:
#   * data-raw/build_data.R uses the family lists to count plants.
#   * app.R uses the names, films, colours and descriptions on screen.
#
# The family lists are hand-picked to suit each setting. They are a bit of fun,
# not a scientific classification. To add a world, add one more entry to WORLDS
# and run data-raw/build_data.R again.
# ------------------------------------------------------------------------------

WORLDS <- list(
  "Arrakis" = list(
    film = "Dune",
    colour = "#C9852A",
    about = "Desert families: cacti, agaves, grasses and other plants that cope with drought.",
    families = c(
      "Agavaceae", "Aizoaceae", "Amaranthaceae", "Anacardiaceae", "Asparagaceae",
      "Brassicaceae", "Burseraceae", "Cactaceae", "Fouquieriaceae", "Frankeniaceae",
      "Poaceae", "Polygonaceae", "Tamaricaceae", "Zygophyllaceae"
    )
  ),
  "Middle-earth" = list(
    film = "The Lord of the Rings",
    colour = "#3F7A52",
    about = "Cool forest and mountain families: oaks, birches, willows, roses and daisies.",
    families = c(
      "Apiaceae", "Araliaceae", "Asteraceae", "Betulaceae", "Cornaceae", "Ericaceae",
      "Fagaceae", "Gentianaceae", "Hydrangeaceae", "Juglandaceae", "Primulaceae",
      "Ranunculaceae", "Rosaceae", "Salicaceae", "Saxifragaceae"
    )
  ),
  "Isla Nublar" = list(
    film = "Jurassic Park",
    colour = "#2E8A99",
    about = "Ancient lineages: ferns, horsetails, conifers, cycads and ginkgo.",
    families = c(
      "Araucariaceae", "Aspleniaceae", "Blechnaceae", "Cupressaceae", "Cyatheaceae",
      "Cycadaceae", "Dennstaedtiaceae", "Dryopteridaceae", "Equisetaceae",
      "Ginkgoaceae", "Isoetaceae", "Marattiaceae", "Ophioglossaceae", "Osmundaceae",
      "Pinaceae", "Podocarpaceae", "Polypodiaceae", "Psilotaceae", "Pteridaceae",
      "Selaginellaceae", "Thelypteridaceae", "Zamiaceae"
    )
  )
)

# The world names, in the order they appear on screen.
WORLD_NAMES <- names(WORLDS)

# A named vector of colours, ready for ggplot2::scale_fill_manual().
WORLD_COLOURS <- vapply(WORLDS, function(world) world$colour, character(1))

# One row per family, saying which world it belongs to. Joining a table of
# plants to this lookup is how each plant gets its world.
FAMILY_LOOKUP <- do.call(rbind, lapply(WORLD_NAMES, function(name) {
  data.frame(family = WORLDS[[name]]$families, world = name)
}))
