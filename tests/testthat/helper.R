# testthat runs each test file from inside tests/testthat. The app reads its
# files with paths like "data/meta.rds", so each test first moves to the project
# folder. withr puts the working directory back when the test ends.
in_project <- function(env = parent.frame()) {
  withr::local_dir(file.path("..", ".."), .local_envir = env)
}
