# Checks on the data tables in data/, which data-raw/build_data.R builds.

library(dplyr)

test_that("every table has the columns the app expects", {
  in_project()
  expect_named(readRDS("data/world_counts.rds"), c("state", "world", "n"))
  expect_named(readRDS("data/family_counts.rds"), c("state", "world", "family", "n"))
  expect_named(readRDS("data/world_totals.rds"), c("world", "n_national"))
  expect_named(readRDS("data/shared_counts.rds"), c("state_a", "state_b", "n"))
})

test_that("every state has a count for every world", {
  in_project()
  source("R/worlds.R", local = TRUE)
  world_counts <- readRDS("data/world_counts.rds")
  meta <- readRDS("data/meta.rds")

  expect_length(meta$states, 50)
  expect_equal(nrow(world_counts), length(meta$states) * length(WORLD_NAMES))
  expect_setequal(world_counts$world, WORLD_NAMES)
})

test_that("the family counts add up to the world counts", {
  in_project()
  world_counts <- readRDS("data/world_counts.rds")
  family_totals <- readRDS("data/family_counts.rds") |>
    count(state, world, wt = n, name = "n")

  expect_equal(arrange(family_totals, state, world), arrange(world_counts, state, world))
})

test_that("only the families listed in R/worlds.R are counted", {
  in_project()
  source("R/worlds.R", local = TRUE)
  family_counts <- readRDS("data/family_counts.rds")

  expect_true(all(family_counts$family %in% FAMILY_LOOKUP$family))
  # No family may belong to two worlds, or its plants would be counted twice.
  expect_false(any(duplicated(FAMILY_LOOKUP$family)))
})

test_that("no state has more plants in a world than the whole country", {
  in_project()
  checked <- readRDS("data/world_counts.rds") |>
    left_join(readRDS("data/world_totals.rds"), by = "world")

  expect_true(all(checked$n > 0))
  expect_true(all(checked$n <= checked$n_national))
})

test_that("known counts have not changed", {
  in_project()
  world_counts <- readRDS("data/world_counts.rds")
  family_counts <- readRDS("data/family_counts.rds")

  arizona <- filter(world_counts, state == "Arizona")
  expect_equal(arizona$n[arizona$world == "Arrakis"], 1399)
  expect_equal(arizona$n[arizona$world == "Middle-earth"], 1679)
  expect_equal(arizona$n[arizona$world == "Isla Nublar"], 205)

  cacti <- filter(family_counts, state == "Arizona", family == "Cactaceae")
  expect_equal(cacti$n, 168)
})
