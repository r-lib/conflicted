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

test_that("detaching and unloading conflicted removes .conflicts", {
  lib <- local_installed_conflicted()

  res <- callr::r(
    function() {
      before <- search()
      library(conflicted)
      detach("package:conflicted", unload = TRUE)
      list(before = before, after = search())
    },
    libpath = c(lib, .libPaths())
  )
  expect_equal(res$after, res$before)
})

test_that("preferences survive startup when default packages attach", {
  skip_if_not_installed("dplyr")

  lib <- local_installed_conflicted()

  profile <- tempfile(fileext = ".R")
  defer(unlink(profile))
  writeLines(
    c(
      "library(dplyr)",
      "conflicted::conflicts_prefer(dplyr::filter)"
    ),
    profile
  )

  uses_dplyr <- callr::r(
    function() {
      identical(filter, dplyr::filter)
    },
    libpath = c(lib, .libPaths()),
    user_profile = TRUE,
    env = c(R_PROFILE_USER = profile)
  )
  expect_identical(uses_dplyr, TRUE)
})

test_that("policy_silence() only fills in missing warn", {
  expect_equal(policy_silence(NULL), list(warn = FALSE))
  expect_equal(
    policy_silence(list(error = TRUE)),
    list(error = TRUE, warn = FALSE)
  )
  expect_null(policy_silence(list(warn = TRUE)))
  expect_null(policy_silence("strict"))
})

test_that("attaching sets conflicts.policy and unloading restores it", {
  lib <- local_installed_conflicted()

  res <- callr::r(
    function() {
      options(conflicts.policy = NULL)
      library(conflicted)
      attached <- getOption("conflicts.policy")
      detach("package:conflicted", unload = TRUE)
      list(attached = attached, unloaded = getOption("conflicts.policy"))
    },
    libpath = c(lib, .libPaths())
  )
  expect_equal(res$attached, list(warn = FALSE))
  expect_null(res$unloaded)
})

test_that("unloading keeps conflicts.policy if user changed it", {
  lib <- local_installed_conflicted()

  res <- callr::r(
    function() {
      options(conflicts.policy = NULL)
      library(conflicted)
      options(conflicts.policy = "strict")
      detach("package:conflicted", unload = TRUE)
      getOption("conflicts.policy")
    },
    libpath = c(lib, .libPaths())
  )
  expect_equal(res, "strict")
})

test_that("attaching leaves a string conflicts.policy alone", {
  lib <- local_installed_conflicted()

  res <- callr::r(
    function() {
      options(conflicts.policy = "depends.ok")
      library(conflicted)
      getOption("conflicts.policy")
    },
    libpath = c(lib, .libPaths())
  )
  expect_equal(res, "depends.ok")
})
