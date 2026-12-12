test_that("conflict_scout prints usefully", {
  expect_snapshot({
    conflict_scout("dplyr")
    conflict_scout(c("rlang", "pkgload"))
  })
})

test_that("primitive functions are never supersets", {
  pkgload::load_all(test_path("primitive"), quiet = TRUE)
  on.exit(pkgload::unload("primitive"))

  expect_false(is_superset("sum", "primitive", "base"))
  expect_equal(
    superset_principle("sum", c("primitive", "base")),
    c("primitive", "base")
  )
})

test_that("superset", {
  # by definition/design, there are no real conflicts in base functions
  expect_equal(superset_principle("cbind", c("base", "methods")), character())

  skip_if_not_installed("Matrix")
  # Automatically created S4 generics obey the superset principle
  expect_equal(superset_principle("print", c("base", "Matrix")), character())
  # Even if the arguments have been customised
  expect_equal(superset_principle("rcond", c("base", "Matrix")), character())
})

test_that("superset handles special cases", {
  expect_false(is_superset("lag", "dplyr", "stats"))

  superset <- list(
    mean = \(...) 1,
    median = \(x, na.rm = FALSE, ...) 1,
    cor = \(x) 1,
    var = 10
  )
  local_mocked_bindings(
    getExportedValue = function(pkg, name) {
      if (pkg == "superset") {
        superset[[name]]
      } else {
        base::getExportedValue(pkg, name)
      }
    }
  )

  expect_true(is_superset("mean", "superset", "base"))
  expect_true(is_superset("median", "superset", "stats"))
  expect_false(is_superset("cor", "superset", "stats"))
  expect_false(is_superset("var", "superset", "stats"))
})

test_that("multiple non-base packages always conflict", {
  expect_equal(
    superset_principle("x", c("base", "pkga", "pkgb")),
    c("base", "pkga", "pkgb")
  )
})

test_that("functions aren't conflicts with non-functions", {
  pkgload::load_all(test_path("funmatch"), quiet = TRUE)
  on.exit(pkgload::unload("funmatch"))

  expect_equal(function_lookup("pi", c("base", "funmatch")), character())
  expect_equal(function_lookup("median", c("stats", "funmatch")), character())
})

test_that("can find conflicts with data", {
  pkgload::load_all(test_path("data"), quiet = TRUE)
  on.exit(pkgload::unload("data"))

  expect_named(conflict_scout(c("datasets", "data")), "mtcars")
})

test_that("preferences are obeyed", {
  pkgload::load_all(test_path("prefs"), quiet = TRUE)
  withr::defer(pkgload::unload("prefs"))

  on.exit(prefs_reset(), add = TRUE)

  expect_snapshot({
    conflict_scout(c("rlang", "prefs"))
    conflicts_prefer(rlang::set_names())
    conflict_scout(c("rlang", "prefs"))
  })
})

test_that("preferred functions are bound when conflicts are registered", {
  pkgload::load_all(test_path("prefs"), quiet = TRUE)
  withr::defer(pkgload::unload("prefs"))
  on.exit(prefs_reset(), add = TRUE)
  on.exit(conflicts_reset(), add = TRUE)

  conflict_prefer("set_names", "rlang", quiet = TRUE)
  env <- conflicts_register(c("rlang", "prefs"))

  expect_named(conflict_scout(c("rlang", "prefs")), character())
  expect_identical(env_get(env, "set_names"), rlang::set_names)
})

test_that("using canonical reference", {
  pkgload::load_all(test_path("pipe"), quiet = TRUE)
  withr::defer(pkgload::unload("pipe"))

  expect_snapshot({
    conflict_scout(c("testthat", "dplyr", "pipe"))
  })
})

test_that("subset conflict reports preserve the total", {
  report <- new_conflict_report(
    list(b = c("pkgb", "pkga"), a = c("pkgc", "pkgb")),
    n = 3
  )
  subset <- report[c(2, 1)]

  expect_equal(attr(subset, "n"), 3)
  expect_snapshot(print(subset))
})

# moved functions ----------------------------------------------------

test_that(".Deprecated call contains function name", {
  f <- function() {
    .Deprecated("pkg::x")
  }

  expect_false(has_moved("pkg", "foo", f))
  expect_true(has_moved("pkg", "x", f))
})

test_that("returns FALSE for weird inputs", {
  expect_false(has_moved(obj = 20))
  expect_false(has_moved(obj = mean))
  expect_false(has_moved("pkg", "f", \() {}))
  expect_false(has_moved("pkg", "f", \() 1))
  expect_false(has_moved("pkg", "f", \(x) if (x) 1))
  expect_false(has_moved("pkg", "f", \() x <- 1))
  expect_false(has_moved("pkg", "f", \() .Deprecated()))
  expect_false(has_moved("pkg", "f", \() .Deprecated(1)))
})
