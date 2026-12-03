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

test_that("preferences survive startup when default packages attach", {
  skip_if_not_installed("dplyr")

  profile <- withr::local_tempfile()
  writeLines(
    c(
      "library(dplyr)",
      "conflicted::conflicts_prefer(dplyr::filter, .quiet = TRUE)"
    ),
    profile
  )
  withr::local_envvar(c(
    R_PROFILE_USER = profile,
    R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
    R_DEFAULT_PACKAGES = "datasets,utils,grDevices,graphics,stats,methods"
  ))

  exe <- if (.Platform$OS.type == "windows") "Rterm.exe" else "R"
  output <- system2(
    file.path(R.home("bin"), exe),
    c(
      "--slave",
      "--no-environ",
      "--no-site-file",
      "--no-restore",
      "--no-save",
      "-e",
      shQuote('cat("uses dplyr filter:", identical(filter, dplyr::filter))')
    ),
    stdout = TRUE,
    stderr = TRUE
  )
  expect_match(output, "uses dplyr filter: TRUE", all = FALSE)
})

test_that("preferences only apply while their winner is available", {
  skip_if_not_installed("dplyr")

  result <- callr::r(function() {
    library(conflicted)
    conflicts_prefer(dplyr::filter, .quiet = TRUE)
    before <- identical(filter, stats::filter)

    library(dplyr)
    during <- identical(filter, dplyr::filter)
    conflicts_prefer(utils::filter, .quiet = TRUE)
    unresolved <- "filter" %in% names(conflict_scout())

    conflicts_prefer(dplyr::filter, .quiet = TRUE)
    detach("package:dplyr")
    after <- identical(filter, stats::filter)

    c(before = before, during = during, unresolved = unresolved, after = after)
  })
  expect_equal(
    result,
    c(before = TRUE, during = TRUE, unresolved = TRUE, after = TRUE)
  )
})
