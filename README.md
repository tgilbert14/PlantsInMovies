# Plants in Movies

Which US states have the plants of Arrakis, Middle-earth and Isla Nublar?

A small R Shiny app. Each movie world is a hand-picked list of plant families. The app counts how many plants from those families are on each state's [USDA PLANTS](https://plants.usda.gov/) list, then draws the result.

[Open the app](https://019ecc91-3c6c-bee2-f824-0ea23fc60ac6.share.connect.posit.cloud/) · [Cover page](https://tgilbert14.github.io/PlantsInMovies/)

![The app comparing Arizona, California and Maine](docs/assets/app-screenshot.png)

## What the app shows

| Figure | Question it answers |
|---|---|
| How the states compare | How many plants from each world are on each state's list? |
| Which plant families make up the count | Which families are behind a state's count for one world? |
| Plants the places share | How many plants do the chosen states have in common? |

Under every figure there is a download for the numbers (CSV) and the picture (PNG), a data table, and the R code that made the figure.

The three worlds:

| World | Film | Plant families |
|---|---|---|
| Arrakis | Dune | 14 desert families, such as cacti, agaves and grasses |
| Middle-earth | The Lord of the Rings | 15 cool forest and mountain families, such as oaks, willows and daisies |
| Isla Nublar | Jurassic Park | 22 ancient lineages, such as ferns, conifers and cycads |

The worlds are for fun. A match does not mean a plant appeared in the film.

## How it works

```text
data-raw/usda_plants_by_state.csv     the raw USDA lists (253,544 rows, 31 MB)
              |
              |   data-raw/build_data.R counts the plants once
              v
data/*.rds                            five small tables (about 10 KB in total)
              |
              |   app.R reads the tables when it starts
              v
the Shiny app                         three figures that react to the chosen states
```

The app never reads the raw file. Counting ahead of time is what lets it start quickly.

## What is in the repository

| Path | What it holds |
|---|---|
| `app.R` | The app: set-up, then the page (UI), then the reactions (server) |
| `R/worlds.R` | The three worlds and their plant families. The one place they are defined |
| `R/chart_worlds.R` | Figure 1: its data step and its ggplot2 chart |
| `R/chart_families.R` | Figure 2: its data step and its ggplot2 chart |
| `R/chart_shared.R` | Figure 3: its data step and its circlize chord diagram |
| `R/helpers.R` | Colours, the figure theme and small page pieces |
| `www/styles.css` | The page styles |
| `data/` | The five tables the app loads |
| `data-raw/` | The raw USDA file and the script that builds `data/` |
| `tests/` | Tests for the data, the figures and the server |
| `scripts/` | Two upkeep scripts: the deploy manifest and the share picture |
| `docs/` | The cover page, served by GitHub Pages |
| `manifest.json` | The file list and package versions for Posit Connect Cloud |

## Run it on your computer

You need R 4.1 or later. Install the packages once:

```r
install.packages(c("shiny", "bslib", "dplyr", "ggplot2", "ggiraph", "circlize"))
```

Then open `PlantsInMovies.Rproj` in RStudio and run:

```r
shiny::runApp()
```

## Rebuild the data

Only needed after changing the raw file or `R/worlds.R`. It needs the `readr` package and takes a few seconds.

```sh
Rscript data-raw/build_data.R
```

## Run the tests

The tests need the `testthat` package.

```sh
Rscript tests/run_tests.R
```

The same tests run on GitHub for every pull request.

## Things to try

These are ordered from quick to longer.

1. **Change the starting states.** Edit `DEFAULT_STATES` in `app.R`.
2. **Show more families in figure 2.** Change `n_top` in `families_data()` and see what happens to the colours and the legend.
3. **Move a family.** In `R/worlds.R`, move a family from one world to another, rebuild the data, and run the tests. At least one will fail. Read it and work out why.
4. **Add a fourth world.** Add an entry to `WORLDS` with a film, a colour, a description and a list of families. Rebuild the data and run the app. Find the places in the code and the tests that assumed three worlds.
5. **Make the comparison fairer.** Large states have long plant lists, so they score high in every world. Add a third measure to figure 1: a state's count divided by the total number of plants on that state's list.
6. **Write a test first.** Pick a number you can check by hand in the raw file, write a test for it in `tests/testthat/test-data.R`, and run it.

## Data

The plant lists come from the USDA PLANTS database, the federal checklist of plants recorded in each state. The file in `data-raw/` is an export of those lists: 34,400 plants across 49 states and Puerto Rico. Rhode Island is not in the export.

A plant here is one USDA symbol. A symbol can be a species, a subspecies or a variety, so the counts are higher than a count of species would be.

USDA PLANTS data is in the public domain. Please credit it as: USDA, NRCS. The PLANTS Database (https://plants.usda.gov). National Plant Data Team, Greensboro, NC, USA.

## Deploying

See [DEPLOY.md](DEPLOY.md).

## Licence and credits

The code is under the [MIT licence](LICENSE). Built by Tim Gilbert at [Desert Data Labs](https://desertdatalabs.com), Tucson, Arizona.

The illustration on the cover page was made with AI. This project is not affiliated with the USDA or any film studio.
