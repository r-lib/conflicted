test_that("shimmed arguments match unshimmed", {
  shims_bind()
  expect_equal(formals(require), formals(base::require))
  expect_equal(formals(library), formals(base::library))
})

test_that("shims load package with conflicts silently", {
  col_red <- function() {}
  shims_bind()

  expect_message(library(cli), NA)
  detach("package:cli")

  expect_message(require(cli, quietly = TRUE), NA)
  detach("package:cli")
})

test_that("detaching package removes shims", {
  conflict <- "ns_env"
  skip_if_not(conflict %in% pkg_ls("pkgload") && conflict %in% pkg_ls("rlang"))
  shims_bind()

  library(pkgload)
  library(rlang)
  expect_true(exists(conflict, ".conflicts", inherits = FALSE))

  detach("package:pkgload")
  detach("package:rlang")
  expect_false(exists(conflict, ".conflicts", inherits = FALSE))
})

test_that("shimmed help returns same as unshimmed", {
  shims_bind()

  expect_equal(
    library(help = "rlang"),
    base::library(help = "rlang")
  )

  expect_equal(
    library(help = rlang),
    base::library(help = rlang)
  )
})

test_that("shimmed library() returns same as unshimmed", {
  shims_bind()
  lib <- tempfile()
  dir.create(lib)
  defer(unlink(lib, recursive = TRUE))

  expect_equal(
    suppressWarnings(library(lib.loc = lib)),
    suppressWarnings(base::library(lib.loc = lib))
  )
})

# package_name ------------------------------------------------------------

test_that("package_name mimics library", {
  expect_equal(package_name(quo(ggplot2)), "ggplot2")

  x <- "ggplot2"
  expect_equal(package_name(quo(x), TRUE), "ggplot2")
})

test_that("package_name throws errors with invalid names", {
  package_name_ <- function(x) {
    package_name(quo(x), character.only = TRUE)
  }

  expect_snapshot(error = TRUE, {
    package_name_(c("x", "y"))
    package_name_(1:10)
    package_name_(NA_character_)
    package_name_("")
  })
})

test_that("help_conflicted() opens help for the first package", {
  h <- help_conflicted("plot", c("graphics", "base"))
  expect_equal(basename(dirname(dirname(unclass(h)))), "graphics")
})

test_that("help shims open the picked package for conflicted topics", {
  env <- local_help_shims(list(plot = "graphics"))

  expect_equal(help_pkgs(eval(quote(?plot), env)), "graphics")
  expect_equal(help_pkgs(eval(quote(?"plot"), env)), "graphics")
  expect_equal(help_pkgs(eval(quote(help(plot)), env)), "graphics")
  expect_equal(help_pkgs(eval(quote(help("plot")), env)), "graphics")
})

test_that("help preserves options and character variables for conflicted names", {
  env <- local_help_shims(list(plot = "graphics"))
  h <- eval(quote(help(plot, help_type = "pdf")), env)
  expect_equal(attr(h, "type"), "pdf")

  env$plot <- "mean"
  expect_equal(help_pkgs(eval(quote(help(plot)), env)), "base")
})

test_that("help shims forward everything else", {
  env <- local_help_shims(list(plot = "graphics"))

  expect_equal(help_pkgs(eval(quote(?mean), env)), "base")
  expect_equal(help_pkgs(eval(quote(help(mean)), env)), "base")
  expect_equal(help_pkgs(eval(quote(?base::plot), env)), "base")
  expect_equal(
    help_pkgs(eval(quote(help(plot, package = "base")), env)),
    "base"
  )
  expect_equal(help_pkgs(eval(quote(package?graphics), env)), "graphics")

  env$topic <- "mean"
  expect_equal(help_pkgs(eval(quote(help(topic)), env)), "base")
})
