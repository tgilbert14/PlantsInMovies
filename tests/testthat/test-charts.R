# Checks on the functions that prepare and draw the three figures.

library(dplyr)
library(ggplot2)
library(ggiraph)

load_project <- function(env = parent.frame()) {
  in_project(env)
  for (file in list.files("R", full.names = TRUE)) sys.source(file, envir = env)
  env$world_counts  <- readRDS("data/world_counts.rds")
  env$family_counts <- readRDS("data/family_counts.rds")
  env$world_totals  <- readRDS("data/world_totals.rds")
  env$shared_counts <- readRDS("data/shared_counts.rds")
}

test_that("figure 1 has one row per state and world, with a correct share", {
  load_project()
  data <- worlds_data(c("Arizona", "Maine"), world_counts, world_totals)

  expect_equal(nrow(data), 6)
  middle_earth <- filter(data, state == "Arizona", world == "Middle-earth")
  expect_equal(middle_earth$share, round(100 * 1679 / 8552, 1))
  expect_s3_class(worlds_chart(data, "count"), "ggplot")
  expect_s3_class(worlds_chart(data, "share", stacked = TRUE), "ggplot")
})

test_that("figure 2 keeps the five largest families and groups the rest", {
  load_project()
  data <- families_data(c("Arizona", "Maine"), "Arrakis", family_counts)

  expect_equal(nlevels(data$family), 6)
  expect_equal(levels(data$family)[1], "Poaceae")
  expect_equal(levels(data$family)[6], "Other families")

  # Grouping families must not lose any plants.
  totals <- count(data, state, wt = n, name = "n")
  expect_equal(totals$n[totals$state == "Arizona"], 1399)

  # Each state's shares add up to 100, allowing for rounding.
  shares <- count(data, state, wt = share, name = "share")
  expect_true(all(abs(shares$share - 100) < 0.5))
  expect_s3_class(families_chart(data, "Arrakis"), "ggplot")
})

test_that("figure 3 links every world to every state and every pair of states", {
  load_project()
  links <- shared_data(c("Arizona", "California", "Maine"), world_counts, shared_counts)

  expect_equal(sum(links$link == "World to state"), 9)
  expect_equal(sum(links$link == "State to state"), 3)
})

test_that("file names are safe for downloads", {
  load_project()
  expect_equal(file_slug(c("Arizona", "New Mexico")), "arizona-new-mexico")
  expect_equal(file_slug(c("A", "B", "C", "D", "E")), "a-b-c-and-2-more")
})
