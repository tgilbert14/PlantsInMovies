# scripts/write_manifest.R
# ------------------------------------------------------------------------------
# Keeps manifest.json up to date. Posit Connect Cloud reads that file to learn
# which files to deploy and which package versions to install.
#
# From the project folder:
#
#   Rscript scripts/write_manifest.R             update the list of files
#   Rscript scripts/write_manifest.R --check     fail if the list is out of date
#   Rscript scripts/write_manifest.R --packages  also re-record package versions
#
# The first form keeps the package versions already in manifest.json, which are
# known to work on Connect Cloud. Use --packages after adding a package.
# ------------------------------------------------------------------------------

# Only these files are deployed. The raw data, tests and scripts stay behind.
runtime_files <- c(
  "app.R",
  "R/chart_families.R", "R/chart_shared.R", "R/chart_worlds.R",
  "R/helpers.R", "R/worlds.R",
  "data/family_counts.rds", "data/meta.rds", "data/shared_counts.rds",
  "data/world_counts.rds", "data/world_totals.rds",
  "www/favicon.svg", "www/styles.css"
)

missing <- runtime_files[!file.exists(runtime_files)]
if (length(missing) > 0) stop("Missing files: ", paste(missing, collapse = ", "))

args <- commandArgs(trailingOnly = TRUE)

if ("--packages" %in% args) {
  rsconnect::writeManifest(appDir = ".", appFiles = runtime_files, appPrimaryDoc = "app.R")
  message("Rebuilt manifest.json with the package versions installed here.")
} else {
  manifest <- jsonlite::read_json("manifest.json")
  files <- lapply(sort(runtime_files), function(file) {
    list(checksum = unname(tools::md5sum(file)))
  })
  names(files) <- sort(runtime_files)

  if ("--check" %in% args) {
    if (!identical(manifest$files, files)) {
      stop("manifest.json is out of date. Run: Rscript scripts/write_manifest.R")
    }
    message("manifest.json matches the ", length(files), " runtime files.")
  } else {
    manifest$files <- files
    jsonlite::write_json(manifest, "manifest.json", auto_unbox = TRUE,
                         pretty = TRUE, null = "null")
    message("Updated the ", length(files), " runtime files in manifest.json.")
  }
}
