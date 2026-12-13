# tests/run_tests.R
# Runs every test in tests/testthat. From the project folder:
#
#   Rscript tests/run_tests.R

library(testthat)
test_dir("tests/testthat", stop_on_failure = TRUE)
