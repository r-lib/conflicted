test_that("unloading removes shims", {
  # Do in separate process to avoid interferring with tests
  in_search <- callr::r(function() {
    library(conflicted)
    pkgload::unload("conflicted")
    ".conflicts" %in% search()
  })
  expect_false(in_search)
})

test_that(".onLoad memoises has_moved", {
  env <- new.env(parent = baseenv())
  env$has_moved <- \(...) TRUE

  onload <- .onLoad
  environment(onload) <- env
  expect_no_error(onload())

  expect_s3_class(env$has_moved, "memoised")
})
