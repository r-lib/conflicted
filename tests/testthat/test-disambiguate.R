test_that("error message is informative", {
  expect_snapshot(error = TRUE, {
    disambiguate_prefix("x", c("a", "b", "c"))()
    disambiguate_prefix("if", c("a", "b", "c"))()
    disambiguate_infix("%in%", c("a", "b", "c"))()
  })
})

test_that("conflict_disambiguate() does nothing without packages", {
  env <- env(existing = 1)

  conflict_disambiguate("x", character(), env)

  expect_identical(env_names(env), "existing")
})

test_that("conflict_disambiguate() binds a single package directly", {
  env <- env()

  conflict_disambiguate("mean", "base", env)

  expect_false(env_binding_are_active(env, "mean"))
  expect_identical(env$mean, base::mean)
})

test_that("conflict_disambiguate() creates active bindings for conflicts", {
  env <- env()

  conflict_disambiguate("x", c("a", "b"), env)
  expect_true(env_binding_are_active(env, "x"))
  expect_error(env$x, class = "conflicted_error_ambiguous")

  conflict_disambiguate("%in%", c("a", "b"), env)
  expect_true(env_binding_are_active(env, "%in%"))
  expect_error(env$`%in%`, class = "conflicted_error_ambiguous")
})

test_that("display namespace if not attached", {
  cnds <- callr::r(
    function(is_devel) {
      # because we're in a subprocess that doesn't inherit options
      testthat::local_reproducible_output()
      if (is_devel) {
        pkgload::load_all(attach = FALSE)
      }
      list(
        prefix = rlang::catch_cnd(
          conflicted:::disambiguate_prefix("x", c("a", "b", "c"))()
        ),
        infix = rlang::catch_cnd(
          conflicted:::disambiguate_infix("%in%", c("a", "b", "c"))()
        )
      )
    },
    list(is_devel = pkgload::is_dev_package("conflicted"))
  )

  expect_snapshot({
    cnds$prefix
    cnds$infix
  })
})

test_that("disambiguation returns NULL when called from save()", {
  fake_save <- function(f) {
    save <- \(...) f()
    save(x = 1)
  }

  expect_null(fake_save(disambiguate_prefix("x", c("a", "b"))))
  expect_null(fake_save(disambiguate_infix("%in%", c("a", "b"))))
})

test_that("from_save() ignores a bare save() call", {
  expect_false(from_save(list(quote(save()))))
  expect_true(from_save(list(quote(save(x, file = "x")))))
})

test_that("is_infix_fun() recognizes operators", {
  expect_false(is_infix_fun("mean"))
  expect_true(is_infix_fun("+"))
  expect_true(is_infix_fun("%in%"))
})

test_that("can save active binding without error", {
  env <- env(
    a = disambiguate_prefix("x", c("a", "b", "c")),
    b = disambiguate_infix("y", c("a", "b", "c"))
  )

  expect_error(save(a, envir = env, file = tempfile()), NA)
  expect_error(save(b, envir = env, file = tempfile()), NA)
})

test_that("ambiguity errors have a class and carry the name and packages", {
  cnd <- catch_cnd(disambiguate_prefix("x", c("a", "b"))())
  expect_s3_class(cnd, "conflicted_error_ambiguous")
  expect_identical(cnd$name, "x")
  expect_identical(cnd$packages, c("a", "b"))

  cnd <- catch_cnd(disambiguate_infix("%in%", c("a", "b"))())
  expect_s3_class(cnd, "conflicted_error_ambiguous")
  expect_identical(cnd$name, "%in%")
  expect_identical(cnd$packages, c("a", "b"))
})
