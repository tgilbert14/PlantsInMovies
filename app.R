# app.R
# ------------------------------------------------------------------------------
# Plants in Movies: a small Shiny app.
#
# It asks one question: which US states have the plants of three movie worlds?
# Each world is a hand-picked list of plant families (see R/worlds.R). The app
# counts how many plants from those families are on each state's USDA list.
#
# How this file is laid out:
#   1. Set-up   load packages, helper files and the small data tables
#   2. UI       what the page looks like
#   3. Server   how the page reacts when someone changes a control
#
# Run it from the project folder with:  shiny::runApp()
# ------------------------------------------------------------------------------

# --- 1. Set-up -----------------------------------------------------------------

library(shiny)
library(bslib)     # page theme
library(dplyr)     # data wrangling
library(ggplot2)   # figures 1 and 2
library(ggiraph)   # hover tooltips on ggplot2 figures
library(circlize)  # figure 3, the chord diagram

source("R/worlds.R")          # the three worlds and their plant families
source("R/helpers.R")         # colours, the figure theme, small page pieces
source("R/chart_worlds.R")    # figure 1
source("R/chart_families.R")  # figure 2
source("R/chart_shared.R")    # figure 3

# The data tables are built ahead of time by data-raw/build_data.R.
world_counts  <- readRDS("data/world_counts.rds")
family_counts <- readRDS("data/family_counts.rds")
world_totals  <- readRDS("data/world_totals.rds")
shared_counts <- readRDS("data/shared_counts.rds")
meta          <- readRDS("data/meta.rds")

DEFAULT_STATES <- c("Arizona", "California", "Maine")
MAX_CHORD_STATES <- 8  # with more than this the chord diagram is unreadable
REPO_URL <- "https://github.com/tgilbert14/PlantsInMovies"

# --- 2. UI ---------------------------------------------------------------------

# One small card per world, shown under the introduction.
world_card <- function(name) {
  world <- WORLDS[[name]]
  total <- world_totals$n_national[world_totals$world == name]
  div(
    class = "world", style = paste0("border-top-color:", world$colour),
    h3(name), p(class = "film", world$film), p(world$about),
    p(class = "note", paste(length(world$families), "plant families ·",
                            format_count(total), "plants nationwide"))
  )
}

ui <- page_fluid(
  title = "Plants in Movies",
  theme = bs_theme(version = 5, bg = PAPER, fg = INK, primary = TEAL,
                   heading_font = "Georgia, serif"),
  tags$head(
    tags$link(rel = "stylesheet", href = "styles.css"),
    tags$link(rel = "icon", href = "favicon.svg"),
    tags$meta(name = "description", content = paste(
      "Compare US states by how many of their plants belong to the plant",
      "families of three movie worlds. Built in R Shiny from USDA PLANTS data."
    ))
  ),

  div(
    class = "page",

    tags$header(
      div(
        class = "links",
        a(href = "#about", "About the data"),
        a(href = REPO_URL, "Code on GitHub"),
        a(href = "https://desertdatalabs.com", "Desert Data Labs")
      ),
      h1("Plants in Movies"),
      p(class = "lead",
        "Which US states have the plants of Arrakis, Middle-earth and Isla Nublar?",
        "Each movie world is a hand-picked list of plant families. The app counts",
        "how many plants from those families are on each state's USDA list.")
    ),

    div(class = "worlds", lapply(WORLD_NAMES, world_card)),

    div(
      class = "controls",
      selectizeInput(
        "states", "States to compare", choices = meta$states,
        selected = DEFAULT_STATES, multiple = TRUE, width = "100%",
        options = list(plugins = list("remove_button"), placeholder = "Choose states")
      ),
      actionButton("reset", "Reset", class = "btn-outline-primary")
    ),

    # Figure 1
    tags$section(
      class = "fig",
      h2("How the states compare"),
      p("Each bar is the number of plants on a state's list that belong to the",
        "world's plant families. Hover over or tap a bar for the details."),
      radioButtons(
        "measure", "Show", inline = TRUE,
        choices = c("Number of plants" = "count", "Share of the national list" = "share")
      ),
      girafeOutput("worlds_plot", height = "auto"),
      p(class = "note", textOutput("measure_note", inline = TRUE)),
      div(class = "downloads",
          downloadButton("worlds_csv", "Download CSV"),
          downloadButton("worlds_png", "Download PNG")),
      table_fold("worlds_table"),
      code_fold(
        "R/chart_worlds.R",
        makes = "A bar chart with one panel per world and one bar per state.",
        uses = "world_counts and world_totals, built from the USDA lists by data-raw/build_data.R."
      )
    ),

    # Figure 2
    tags$section(
      class = "fig",
      h2("Which plant families make up the count"),
      p("A world's count is often driven by one or two large families.",
        "Each bar splits a state's count into its largest families."),
      radioButtons("world", "World", inline = TRUE, choices = WORLD_NAMES),
      girafeOutput("families_plot", height = "auto"),
      div(class = "downloads",
          downloadButton("families_csv", "Download CSV"),
          downloadButton("families_png", "Download PNG")),
      table_fold("families_table"),
      code_fold(
        "R/chart_families.R",
        makes = "A stacked bar per state, split into the five largest families and the rest.",
        uses = "family_counts, built from the USDA lists by data-raw/build_data.R."
      )
    ),

    # Figure 3
    tags$section(
      class = "fig",
      h2("Plants the places share"),
      p("A wider ribbon means more plants in common. A ribbon from a world to a",
        "state counts the state's plants in that world's families. A ribbon between",
        "two states counts every plant on both lists."),
      div(class = "chord", plotOutput("shared_plot")),
      div(class = "downloads",
          downloadButton("shared_csv", "Download CSV"),
          downloadButton("shared_png", "Download PNG")),
      table_fold("shared_table"),
      code_fold(
        "R/chart_shared.R",
        makes = "A chord diagram linking the three worlds and the chosen states.",
        uses = "world_counts and shared_counts, built from the USDA lists by data-raw/build_data.R."
      )
    ),

    tags$section(
      id = "about", class = "about",
      h2("About the data"),
      p("The plant lists come from the",
        a(href = "https://plants.usda.gov/", "USDA PLANTS database", .noWS = "after"),
        ", which keeps a checklist of the plants recorded in each state. This app holds",
        format_count(meta$n_plants), "plants across", length(meta$states),
        "lists: 49 states and Puerto Rico. Rhode Island is not in the export."),
      p("A plant here is one USDA symbol. A symbol can be a species, a subspecies or",
        "a variety, so the counts are higher than a count of species would be."),
      p("The share of the national list is a state's count divided by the number of",
        "plants in the same families nationwide."),
      p("The worlds are for fun. A match does not mean a plant appeared in the film."),
      p(class = "note",
        "Counts built on", meta$built_on, "· Built by",
        a(href = "https://desertdatalabs.com", "Desert Data Labs"),
        "· Not affiliated with the USDA or any film studio ·",
        a(href = REPO_URL, "Source code"))
    )
  )
)

# --- 3. Server -----------------------------------------------------------------

server <- function(input, output, session) {

  # The chosen states. intersect() ignores anything that is not a real state.
  states <- reactive(intersect(input$states, meta$states))

  observeEvent(input$reset, {
    updateSelectizeInput(session, "states", selected = DEFAULT_STATES)
  })

  # TRUE on a phone-sized screen. The figures are then drawn narrower, so the
  # text stays large enough to read.
  is_narrow <- reactive({
    width <- session$clientData$output_worlds_plot_width
    !is.null(width) && width < 600
  })
  figure_width <- reactive(if (is_narrow()) 3.6 else 9)

  # ---- Figure 1: how the states compare ----

  worlds_table <- reactive({
    req(length(states()) > 0)
    worlds_data(states(), world_counts, world_totals)
  })

  worlds_plot <- reactive({
    worlds_chart(worlds_table(), measure = input$measure, stacked = is_narrow())
  })

  # Taller figures for more states, and for stacked panels.
  worlds_height <- reactive({
    one_panel <- length(states()) * 0.4 + 1.3
    if (is_narrow()) one_panel * 3 else one_panel
  })

  output$worlds_plot <- renderGirafe({
    if (length(states()) == 0) return(as_interactive(empty_chart(), height = 2))
    as_interactive(worlds_plot(), width = figure_width(), height = worlds_height())
  })

  output$measure_note <- renderText({
    if (input$measure == "share") {
      "The share is the state's count divided by the world's national count."
    } else {
      "Larger states with longer plant lists tend to have higher counts."
    }
  })

  output$worlds_table <- renderTable({
    worlds_table() |>
      transmute(State = state, World = world, Plants = n,
                `National list` = n_national, `Share (%)` = share)
  }, digits = 1)

  output$worlds_csv <- downloadHandler(
    filename = function() paste0("plants-in-movies-", file_slug(states()), ".csv"),
    content = function(file) write.csv(worlds_table(), file, row.names = FALSE)
  )

  output$worlds_png <- downloadHandler(
    filename = function() paste0("plants-in-movies-", file_slug(states()), ".png"),
    content = function(file) {
      ggsave(file, worlds_plot(), width = 9, height = worlds_height(), dpi = 200)
    }
  )

  # ---- Figure 2: which families make up the count ----

  families_table <- reactive({
    req(length(states()) > 0)
    families_data(states(), input$world, family_counts)
  })

  families_plot <- reactive({
    families_chart(families_table(), input$world, narrow = is_narrow())
  })

  # The legend wraps onto more lines on a narrow screen, so allow more height.
  families_height <- reactive({
    length(states()) * 0.45 + if (is_narrow()) 2.4 else 1.8
  })

  output$families_plot <- renderGirafe({
    if (length(states()) == 0) return(as_interactive(empty_chart(), height = 2))
    as_interactive(families_plot(), width = figure_width(), height = families_height())
  })

  output$families_table <- renderTable({
    families_table() |>
      transmute(State = state, Family = as.character(family), Plants = n,
                `Share (%)` = share)
  }, digits = 1)

  output$families_csv <- downloadHandler(
    filename = function() {
      paste0("plants-in-movies-families-", file_slug(states()), ".csv")
    },
    content = function(file) {
      write.csv(cbind(world = input$world, families_table()), file, row.names = FALSE)
    }
  )

  output$families_png <- downloadHandler(
    filename = function() {
      paste0("plants-in-movies-families-", file_slug(states()), ".png")
    },
    content = function(file) {
      ggsave(file, families_plot(), width = 9, height = families_height(), dpi = 200)
    }
  )

  # ---- Figure 3: plants the places share ----

  shared_table <- reactive({
    req(length(states()) > 0)
    shared_data(states(), world_counts, shared_counts)
  })

  # Draws the chord diagram, or a short message when it cannot be drawn.
  draw_shared <- function() {
    if (length(states()) == 0) {
      print(empty_chart())
    } else if (length(states()) > MAX_CHORD_STATES) {
      print(empty_chart(paste("Choose", MAX_CHORD_STATES,
                              "states or fewer to draw this figure.")))
    } else {
      shared_chart(shared_table())
    }
  }

  output$shared_plot <- renderPlot(draw_shared(), res = 96)

  output$shared_table <- renderTable({
    shared_table() |>
      transmute(From = from, To = to, `Plants in common` = n, Link = link)
  })

  output$shared_csv <- downloadHandler(
    filename = function() paste0("plants-in-movies-shared-", file_slug(states()), ".csv"),
    content = function(file) write.csv(shared_table(), file, row.names = FALSE)
  )

  output$shared_png <- downloadHandler(
    filename = function() paste0("plants-in-movies-shared-", file_slug(states()), ".png"),
    content = function(file) {
      png(file, width = 1600, height = 1600, res = 200)
      on.exit(dev.off())
      draw_shared()
    }
  )
}

shinyApp(ui, server)
