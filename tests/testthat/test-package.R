test_that("pkg_ls() respects exclude", {
  library(callr)
  expect_true("r" %in% pkg_ls("callr"))
  pkgload::unload("callr")

  library(callr, exclude = "r")
  expect_false("r" %in% pkg_ls("callr"))
  pkgload::unload("callr")
})

test_that("pkg_ls() includes re-exports of packages that aren't attached", {
  skip_if_not_installed("dplyr")
  expect_contains(pkg_ls("dplyr"), "%>%")
})

test_that("pkg_data() returns empty for packages without data", {
  expect_equal(pkg_data("base"), character())
})

test_that("pkgs_base() identifies base packages", {
  expect_true(pkgs_base(c("base", "stats")))
  expect_false(pkgs_base(c("base", "dplyr")))
})
