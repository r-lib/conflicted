test_that("can register preference over all or selected packages", {
  local_prefs()

  conflict_preference_register("x1", "pkga", quiet = TRUE)
  conflict_preference_register("x2", "pkga", "pkgb", quiet = TRUE)
  conflict_preference_register("x3", "pkga", c("pkgb", "pkgc"), quiet = TRUE)

  expect_setequal(prefs_ls(), c("x1", "x2", "x3"))
})

test_that("conflict_prefer() checks its inputs", {
  expect_snapshot(error = TRUE, {
    conflict_prefer(1, "base")
    conflict_prefer("mean", "base", quiet = NA)
    conflict_prefer("mean", "notapackage")
    conflict_prefer("notafunction", "base")
  })
})

test_that("conflict_prefer_all() checks its inputs", {
  expect_snapshot(error = TRUE, {
    conflict_prefer_all(c("base", "stats"))
    conflict_prefer_all("base", losers = 1)
  })
})

test_that("conflict_prefer_matching() checks its inputs", {
  expect_snapshot(error = TRUE, {
    conflict_prefer_matching(NA_character_, "base")
  })
})

# resolution --------------------------------------------------------------

test_that("length 1 vector beats all comers", {
  local_prefs()

  conflict_preference_register("x1", "pkga", quiet = TRUE)
  expect_equal(prefs_resolve("x1"), "pkga")
})

test_that("length n vector beats listed others", {
  local_prefs()

  conflict_preference_register("x1", "pkga", "pkgb", quiet = TRUE)
  expect_equal(prefs_resolve("x1", c("pkga", "pkgb")), "pkga")
  expect_equal(
    prefs_resolve("x1", c("pkga", "pkgb", "pkgc")),
    c("pkga", "pkgc")
  )
})


# messaging ----------------------------------------------------------------

test_that("useful messages for specific preferences", {
  local_prefs()

  expect_snapshot({
    conflict_preference_register("mean", "canoodle", c("noodle", "doodle"))
    conflict_preference_register("mean", "canoodle", "boodle")
    conflict_preference_register("+", "canoodle")
  })
})

test_that("messages show whether the winner is attached", {
  local_prefs()

  expect_snapshot({
    conflict_prefer("mean", "base")
    conflict_prefer("file_ext", "tools")
  })
})

test_that("can register preference for multiple functions", {
  local_load_all(test_path("funmatch"), export_all = FALSE)

  local({
    local_prefs()

    expect_snapshot(conflict_prefer_all("funmatch"))
    expect_setequal(prefs_ls(), c("median", "pi"))
  })

  local({
    local_prefs()

    expect_snapshot(conflict_prefer_all("funmatch", "base"))
    expect_setequal(prefs_ls(), "pi")
  })

  local({
    local_prefs()

    expect_snapshot(conflict_prefer_matching("m", "funmatch"))
    expect_setequal(prefs_ls(), "median")
  })
})
