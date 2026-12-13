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

test_that("conflicts_prefer() checks that functions are exported", {
  local_prefs()

  expect_snapshot(error = TRUE, {
    conflicts_prefer(base::mean, notapackage::mean)
    conflicts_prefer(base::mean, base::notafunction)
  })
  expect_equal(prefs_ls(), character())
})
