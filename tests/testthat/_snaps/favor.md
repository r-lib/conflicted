# trailing () is optional

    Code
      conflicts_prefer(dplyr::lag, dplyr::filter())
    Message
      [conflicted] Will prefer dplyr::lag over any other package (once attached).
      [conflicted] Will prefer dplyr::filter over any other package (once attached).

# errors if invalid form

    Code
      conflicts_prefer(1)
    Condition
      Error in `conflicts_prefer()`:
      ! All arguments must be in form `pkg::fun` or `pkg::fun()`.
    Code
      conflicts_prefer(foo())
    Condition
      Error in `conflicts_prefer()`:
      ! All arguments must be in form `pkg::fun` or `pkg::fun()`.
    Code
      conflicts_prefer(dplyr::filter(a = 1))
    Condition
      Error in `conflicts_prefer()`:
      ! All arguments must be in form `pkg::fun` or `pkg::fun()`.

# conflicts_prefer() checks its inputs

    Code
      conflicts_prefer(.quiet = NA)
    Condition
      Error in `conflicts_prefer()`:
      ! `.quiet` must be `TRUE` or `FALSE`, not `NA`.

# conflicts_prefer() checks that functions are exported

    Code
      conflicts_prefer(base::mean, notapackage::mean)
    Condition
      Error in `conflicts_prefer()`:
      ! notapackage is not installed.
    Code
      conflicts_prefer(base::mean, base::notafunction)
    Condition
      Error in `conflicts_prefer()`:
      ! base doesn't export `notafunction()`.

