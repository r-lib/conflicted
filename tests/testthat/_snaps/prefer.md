# conflict_prefer() checks its inputs

    Code
      conflict_prefer(1, "base")
    Condition
      Error in `conflict_prefer()`:
      ! `name` must be a single string, not the number 1.
    Code
      conflict_prefer("mean", "base", quiet = NA)
    Condition
      Error in `conflict_prefer()`:
      ! `quiet` must be `TRUE` or `FALSE`, not `NA`.
    Code
      conflict_prefer("mean", "notapackage")
    Condition
      Error in `conflict_prefer()`:
      ! notapackage is not installed.
    Code
      conflict_prefer("notafunction", "base")
    Condition
      Error in `conflict_prefer()`:
      ! base doesn't export `notafunction()`.

# conflict_prefer_all() checks its inputs

    Code
      conflict_prefer_all(c("base", "stats"))
    Condition
      Error in `conflict_prefer_all()`:
      ! `winner` must be a single string, not a character vector.
    Code
      conflict_prefer_all("base", losers = 1)
    Condition
      Error in `conflict_prefer_all()`:
      ! `losers` must be a character vector or `NULL`, not the number 1.

# conflict_prefer_matching() checks its inputs

    Code
      conflict_prefer_matching(NA_character_, "base")
    Condition
      Error in `conflict_prefer_matching()`:
      ! `pattern` must be a single string, not a character `NA`.

# useful messages for specific preferences

    Code
      conflict_preference_register("mean", "canoodle", c("noodle", "doodle"))
    Message
      [conflicted] Will prefer canoodle::mean over noodle::mean and doodle::mean.
    Code
      conflict_preference_register("mean", "canoodle", "boodle")
    Message
      [conflicted] Removing existing preference.
      [conflicted] Will prefer canoodle::mean over boodle::mean.
    Code
      conflict_preference_register("+", "canoodle")
    Message
      [conflicted] Will prefer canoodle::`+` over any other package.

# can register preference for multiple functions

    Code
      conflict_prefer_all("funmatch")
    Message
      [conflicted] Will prefer funmatch::median over any other package.
      [conflicted] Will prefer funmatch::pi over any other package.

---

    Code
      conflict_prefer_all("funmatch", "base")
    Message
      [conflicted] Will prefer funmatch::pi over base::pi.

---

    Code
      conflict_prefer_matching("m", "funmatch")
    Message
      [conflicted] Will prefer funmatch::median over any other package.

