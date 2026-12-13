# data-raw/build_data.R
# ------------------------------------------------------------------------------
# Turns the raw USDA export into the small tables the app loads.
#
# The raw file has about 250,000 rows and is 31 MB. The app only needs a few
# counts, so this script does the counting once and saves the answers in data/.
# The app then starts quickly and never reads the raw file.
#
# Run it from the project folder whenever the raw file or R/worlds.R changes:
#
#   Rscript data-raw/build_data.R
#
# It writes five files to data/:
#   world_counts.rds   state, world, n          plants per state per world
#   family_counts.rds  state, world, family, n  the same, split by plant family
#   world_totals.rds   world, n_national        plants per world, nationwide
#   shared_counts.rds  state_a, state_b, n      plants two states have in common
#   meta.rds           the list of states and a few facts about the build
# ------------------------------------------------------------------------------

library(dplyr)
library(readr)

source("R/worlds.R")

raw_path <- "data-raw/usda_plants_by_state.csv"

# --- 1. Read the raw file ------------------------------------------------------
# Only three columns are needed. "symbol" is the USDA code for one plant. It can
# be a species, a subspecies or a variety.
raw <- read_csv(raw_path, col_select = c("symbol", "State", "Family"),
                show_col_types = FALSE)

# One row per plant per state. The raw file repeats a plant once for each of its
# older names, so distinct() removes those repeats.
plants <- raw |>
  rename(state = State, family = Family) |>
  distinct(state, symbol, family)

# --- 2. Give each plant its movie world ----------------------------------------
# inner_join() keeps only the plants whose family is in one of the three worlds.
world_plants <- plants |>
  inner_join(FAMILY_LOOKUP, by = "family")

# --- 3. Count -------------------------------------------------------------------
world_counts <- world_plants |>
  count(state, world, name = "n")

family_counts <- world_plants |>
  count(state, world, family, name = "n")

# A plant found in ten states is still one plant nationwide, so drop the state
# column before counting.
world_totals <- world_plants |>
  distinct(world, symbol) |>
  count(world, name = "n_national")

# --- 4. Plants shared by each pair of states ------------------------------------
# Joining the plant list to itself by symbol gives one row for every pair of
# states that share a plant. Keeping state_a < state_b counts each pair once.
state_plants <- plants |> distinct(state, symbol)

shared_counts <- state_plants |>
  inner_join(state_plants, by = "symbol", suffix = c("_a", "_b"),
             relationship = "many-to-many") |>
  filter(state_a < state_b) |>
  count(state_a, state_b, name = "n")

# --- 5. Facts about this build ---------------------------------------------------
meta <- list(
  states   = sort(unique(plants$state)),
  n_plants = n_distinct(plants$symbol),
  n_rows   = nrow(raw),
  source   = "USDA PLANTS database, state checklists",
  built_on = format(Sys.Date(), "%Y-%m-%d")
)

# --- 6. Save ---------------------------------------------------------------------
dir.create("data", showWarnings = FALSE)
saveRDS(world_counts,  "data/world_counts.rds")
saveRDS(family_counts, "data/family_counts.rds")
saveRDS(world_totals,  "data/world_totals.rds")
saveRDS(shared_counts, "data/shared_counts.rds")
saveRDS(meta,          "data/meta.rds")

message("Saved 5 files to data/ from ", format(nrow(raw), big.mark = ","), " raw rows.")
