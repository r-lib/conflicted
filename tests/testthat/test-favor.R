test_that("trailing () is optional", {
  local_prefs()

  expect_snapshot({
    conflicts_prefer(
      dplyr::lag,
      dplyr::filter()
    )
  })
})

test_that("errors if invalid form", {
  expect_snapshot(error = TRUE, {
    conflicts_prefer(1)
    conflicts_prefer(foo())
    conflicts_prefer(dplyr::filter(a = 1))
  })
})

test_that("conflicts_prefer() checks its inputs", {
  expect_snapshot(error = TRUE, {
    conflicts_prefer(.quiet = NA)
  })
})

test_that("conflicts_prefer() accepts an uninstalled winner", {
  # Relied upon by tidymodels and lessR
  local_prefs()
  conflicts_prefer(notapackage::mean, .quiet = TRUE)
  expect_equal(prefs_resolve("mean"), "notapackage")
})

test_that("conflicts_prefer() checks that functions are exported", {
  local_prefs()

  expect_snapshot(error = TRUE, {
    conflicts_prefer(base::mean, base::notafunction)
  })
  expect_equal(prefs_ls(), character())
})

test_that("conflicts_prefer() accepts datasets", {
  local_prefs()
  conflicts_prefer(datasets::mtcars, .quiet = TRUE)
  expect_equal(prefs_resolve("mtcars"), "datasets")
})
