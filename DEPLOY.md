# Deploying Plants in Movies

The app runs on [Posit Connect Cloud](https://connect.posit.cloud), which deploys
a Shiny app straight from a GitHub repository. The cover page runs on GitHub
Pages from the `docs/` folder.

| What | Where |
|---|---|
| App | https://019ecc91-3c6c-bee2-f824-0ea23fc60ac6.share.connect.posit.cloud/ |
| Cover page | https://tgilbert14.github.io/PlantsInMovies/ |

## What gets deployed

Connect Cloud reads `manifest.json`. It lists the files to deploy and the
package versions to install. Only the 13 files the running app needs are
listed: `app.R`, the five files in `R/`, the five tables in `data/`, and the two
files in `www/`. The raw data, the tests and the scripts are not deployed.

## After changing the app

1. Run the tests: `Rscript tests/run_tests.R`
2. Update the manifest: `Rscript scripts/write_manifest.R`
3. Commit and push to `main`.
4. Open the app's address and check that the change is there.

Step 2 keeps the package versions already in `manifest.json`. After adding a
new package, run `Rscript scripts/write_manifest.R --packages` instead. That
needs the `rsconnect` package.

## After changing the data or the worlds

1. Replace `data-raw/usda_plants_by_state.csv`, or edit `R/worlds.R`.
2. Rebuild the tables: `Rscript data-raw/build_data.R`
3. Follow the four steps above.

## First-time set-up on Connect Cloud

1. Sign in at https://connect.posit.cloud.
2. Choose **Publish**, then **Shiny**.
3. Pick this repository and the `main` branch. The app is at the repository root.
4. Connect Cloud installs the packages and starts the app. The first build takes
   a few minutes.
