# Runs the real server function without a browser and checks how it reacts.

library(shiny)

test_that("the server follows the controls", {
  in_project()
  app <- source("app.R", local = new.env())$value

  testServer(app, {
    session$setInputs(states = c("Arizona", "California", "Maine"),
                      measure = "count", world = "Arrakis")
    expect_equal(nrow(worlds_table()), 9)
    expect_equal(nrow(shared_table()), 12)
    expect_equal(levels(families_table()$family)[1], "Poaceae")

    # Changing the world changes the families.
    session$setInputs(world = "Middle-earth")
    expect_equal(levels(families_table()$family)[1], "Asteraceae")

    # Anything that is not a state is ignored.
    session$setInputs(states = c("Arizona", "Not a place"))
    expect_equal(states(), "Arizona")

    # With no state chosen, the tables wait and do not fail.
    session$setInputs(states = character())
    expect_error(worlds_table(), class = "shiny.silent.error")

    # Every state at once still works.
    session$setInputs(states = readRDS("data/meta.rds")$states)
    expect_equal(nrow(worlds_table()), 150)
  })
})
