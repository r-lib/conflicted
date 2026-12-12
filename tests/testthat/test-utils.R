test_that("canonical_objs()", {
  expect_equal(
    canonical_objs(
      list(
        magrittr = dplyr::`%>%`,
        testthat = dplyr::`%>%`,
        dplyr = dplyr::`%>%`
      ),
      "%>%"
    ),
    list(magrittr = dplyr::`%>%`)
  )

  # Only using packages that are attached, in order
  expect_equal(
    canonical_objs(
      list(
        testthat = dplyr::`%>%`,
        dplyr = dplyr::`%>%`
      ),
      "%>%"
    ),
    list(testthat = dplyr::`%>%`)
  )

  expect_equal(
    canonical_objs(
      list(
        dplyr = dplyr::`%>%`,
        testthat = dplyr::`%>%`
      ),
      "%>%"
    ),
    list(dplyr = dplyr::`%>%`)
  )
})

test_that("canonical_objs() handles failed roundtrips", {
  obj <- \() {}
  environment(obj) <- asNamespace("stats")

  result <- canonical_objs(list(stats = obj), "median")
  expect_equal(unname(result), list())
  expect_equal(names(result), character())
})

test_that("invert() handles empty input", {
  expect_null(invert(list()))
})

test_that("pkg_devtools() handles unloaded namespaces", {
  expect_false(pkg_devtools("conflicted-not-a-package"))
})

test_that("cat_line() writes a line", {
  expect_output(cat_line("a", "b"), "^ab$")
})
