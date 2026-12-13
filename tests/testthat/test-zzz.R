test_that("detaching package attached before conflicted updates conflicts", {
  skip_if_not_installed("dplyr")

  lib <- local_installed_conflicted()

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

  lib <- local_installed_conflicted()

  profile <- tempfile(fileext = ".R")
  defer(unlink(profile))
  writeLines(
    c(
      "library(dplyr)",
      "conflicted::conflicts_prefer(dplyr::filter, .quiet = TRUE)"
    ),
    profile
  )

  uses_dplyr <- callr::r(
    function() {
      identical(filter, dplyr::filter)
    },
    libpath = c(lib, .libPaths()),
    user_profile = TRUE,
    env = c(
      R_PROFILE_USER = profile,
      R_DEFAULT_PACKAGES = "datasets,utils,grDevices,graphics,stats,methods"
    )
  )
  expect_identical(uses_dplyr, TRUE)
})

test_that("preferences only apply while their winner is available", {
  skip_if_not_installed("dplyr")

  lib <- local_installed_conflicted()

  result <- callr::r(
    function() {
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

      c(
        before = before,
        during = during,
        unresolved = unresolved,
        after = after
      )
    },
    libpath = c(lib, .libPaths())
  )
  expect_equal(
    result,
    c(before = TRUE, during = TRUE, unresolved = TRUE, after = TRUE)
  )
})
