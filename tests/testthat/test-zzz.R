test_that("detaching package attached before conflicted updates conflicts", {
  skip_if_not_installed("dplyr")

  lib <- NULL
  if (!nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))) {
    lib <- tempfile("conflicted-lib-")
    dir.create(lib)
    defer(unlink(lib, recursive = TRUE))

    install.packages(
      pkgload::pkg_path(),
      lib = lib,
      repos = NULL,
      type = "source",
      dependencies = FALSE,
      quiet = TRUE,
      INSTALL_opts = c(
        "--no-docs",
        "--no-html",
        "--no-help",
        "--no-byte-compile",
        "--no-test-load"
      )
    )
  }

  res <- callr::r(
    function() {
      library(dplyr, warn.conflicts = FALSE)
      library(conflicted)

      before <- exists("filter", ".conflicts", inherits = FALSE)
      detach("package:dplyr")
      after_first <- exists("filter", ".conflicts", inherits = FALSE)

      library(dplyr)
      reattached <- exists("filter", ".conflicts", inherits = FALSE)
      detach("package:dplyr")
      after_second <- exists("filter", ".conflicts", inherits = FALSE)

      c(
        before = before,
        after_first = after_first,
        reattached = reattached,
        after_second = after_second
      )
    },
    libpath = c(lib, .libPaths())
  )

  expect_equal(
    res,
    c(
      before = TRUE,
      after_first = FALSE,
      reattached = TRUE,
      after_second = FALSE
    )
  )
})

test_that("unloading removes shims", {
  # Do in separate process to avoid interferring with tests
  in_search <- callr::r(function() {
    library(conflicted)
    pkgload::unload("conflicted")
    ".conflicts" %in% search()
  })
  expect_false(in_search)
})
