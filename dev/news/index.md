# Changelog

## conflicted (development version)

- The error for an ambiguous function now has class
  `conflicted_error_ambiguous` and carries the function’s `name` and the
  `packages` that export it, so other tools can offer the choice without
  parsing the message
  ([\#135](https://github.com/r-lib/conflicted/issues/135)).
- `?` and [`help()`](https://rdrr.io/r/utils/help.html) no longer error
  for functions whose conflict conflicted resolves automatically, such
  as [`intersect()`](https://generics.r-lib.org/reference/setops.html)
  with dplyr attached or [`mean()`](https://rdrr.io/r/base/mean.html)
  with Matrix attached ([@greglum](https://github.com/greglum),
  [\#137](https://github.com/r-lib/conflicted/issues/137)).
- [`conflict_prefer()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and
  [`conflicts_prefer()`](https://conflicted.r-lib.org/dev/reference/conflicts_prefer.md)
  once again accept datasets, such as
  `conflicts_prefer(datasets::mtcars)`
  ([@greglum](https://github.com/greglum),
  [\#138](https://github.com/r-lib/conflicted/issues/138)).

## conflicted 1.3.0

CRAN release: 2026-12-16

### New features

- conflicted now works in `.Rprofile`. Preferences declared there take
  effect after R attaches its default packages
  ([\#91](https://github.com/r-lib/conflicted/issues/91)).
- `?` and [`help()`](https://rdrr.io/r/utils/help.html) now open the
  help page for the function that conflicted would select, honoring any
  preference you’ve declared, instead of listing all matching packages
  ([\#19](https://github.com/r-lib/conflicted/issues/19)).

### Bug fixes and minor improvements

- conflicted now requires R \>= 4.1.0.
- Detaching a package now removes its conflicts even if you attached it
  before loading conflicted
  ([\#123](https://github.com/r-lib/conflicted/issues/123)).
- [`conflict_prefer()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and related functions now identify invalid arguments and report the
  expected type
  ([\#103](https://github.com/r-lib/conflicted/issues/103)).
- [`conflict_prefer()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and
  [`conflicts_prefer()`](https://conflicted.r-lib.org/dev/reference/conflicts_prefer.md)
  now throw an error if the preferred package is installed but doesn’t
  export the function. If the package isn’t attached, the message
  explains that the preference won’t take effect until you attach it
  ([\#92](https://github.com/r-lib/conflicted/issues/92)).
- [`conflict_prefer()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and
  [`conflicts_prefer()`](https://conflicted.r-lib.org/dev/reference/conflicts_prefer.md)
  once again ensure that the preferred function wins regardless of the
  order in which you attach packages
  ([@M-Colley](https://github.com/M-Colley),
  [\#129](https://github.com/r-lib/conflicted/issues/129)).
- [`library()`](https://rdrr.io/r/base/library.html) and
  [`require()`](https://rdrr.io/r/base/library.html) now silence
  redundant masking messages from packages attached via `Depends` by
  default ([\#113](https://github.com/r-lib/conflicted/issues/113)).

## conflicted 1.2.1

CRAN release: 2026-12-01

- Compatibility fix for upcoming R-devel release.
- [`conflict_scout()`](https://conflicted.r-lib.org/dev/reference/conflict_scout.md)
  refers to the package where the function was defined, for reexported
  functions ([\#93](https://github.com/r-lib/conflicted/issues/93)).
- [`conflict_scout()`](https://conflicted.r-lib.org/dev/reference/conflict_scout.md)
  no longer returns functions whose conflicts have been resolved
  manually or automatically
  ([\#95](https://github.com/r-lib/conflicted/issues/95)).

## conflicted 1.2.0

CRAN release: 2023-02-01

- New
  [`conflicts_prefer()`](https://conflicted.r-lib.org/dev/reference/conflicts_prefer.md)
  to easily declare multiple preferences at once:
  `conflicts_prefer(dplyr::filter, lubridate::week, ...)`
  ([\#82](https://github.com/r-lib/conflicted/issues/82)).

- Disambiguation message now provides clickable preferences
  ([\#74](https://github.com/r-lib/conflicted/issues/74)).

- Conflicts now take into account the `include.only` and `exclude`
  arguments that you might have specified in
  [`library()`](https://rdrr.io/r/base/library.html)
  ([\#84](https://github.com/r-lib/conflicted/issues/84)).

- [`conflict_prefer_all()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and
  [`conflict_prefer_matching()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  are now much faster. And when `losers` is supplied, they only register
  the minimal necessary number of conflicts.

## conflicted 1.1.0

CRAN release: 2021-11-26

- New
  [`conflict_prefer_all()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  and
  [`conflict_prefer_matching()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  to prefer functions en masse
  ([\#51](https://github.com/r-lib/conflicted/issues/51)).

- Improvements to conflict detection and resolution:

  - Reports conflicts involving lazy loaded datasets
    ([\#54](https://github.com/r-lib/conflicted/issues/54)).

  - Don’t report conflicts involving a `standardGeneric`
    ([\#47](https://github.com/r-lib/conflicted/issues/47)).

  - Better handling of conflicts cleared by superset principle: if there
    is a conflict all functions (including any base functions) are
    reported, and if there isn’t a conflict, no packages are reported
    (instead of 1)
    ([\#47](https://github.com/r-lib/conflicted/issues/47)).

  - Don’t report conflict between a function and a non-function
    ([\#30](https://github.com/r-lib/conflicted/issues/30)).

  - Conflicts involving a primitive function no longer error
    ([@nerskin](https://github.com/nerskin),
    [\#46](https://github.com/r-lib/conflicted/issues/46),
    [\#48](https://github.com/r-lib/conflicted/issues/48)).

## conflicted 1.0.4

CRAN release: 2019-06-21

- Fixes for dev rlang

## conflicted 1.0.3

CRAN release: 2019-05-01

- Fix \> vs \>= mistake

## conflicted 1.0.2

CRAN release: 2019-03-29

- Align with changes to R 3.6

## conflicted 1.0.1

CRAN release: 2018-10-02

- Internal `has_moved()` function no longer fails when it encounters a
  call to [`.Deprecated()`](https://rdrr.io/r/base/Deprecated.html) with
  no arguments ([\#29](https://github.com/r-lib/conflicted/issues/29)).

- `.conflicts` environment is correctly removed and replaced each time a
  new package is loaded
  ([\#28](https://github.com/r-lib/conflicted/issues/28)).

## conflicted 1.0.0

CRAN release: 2018-09-15

#### New functions

- [`conflict_scout()`](https://conflicted.r-lib.org/dev/reference/conflict_scout.md)
  reports all conflicts found with a set of packages.

- [`conflict_prefer()`](https://conflicted.r-lib.org/dev/reference/conflict_prefer.md)
  allows you to declare a persistent preference (within a session) for
  one function over another
  ([\#4](https://github.com/r-lib/conflicted/issues/4)).

#### Improve conflict resolution

- conflicts now generally expects packages that override functions in
  base packages to obey the “superset principle”, i.e. that
  `foo::bar(...)` must return the same value of `base::bar(...)`
  whenever the input is not an error. In other words, if you override a
  base function you can only extend the API, not change or reduce it.

  There are two exceptions. If the arguments of the two functions are
  not compatible (i.e. the function in the package doesn’t include all
  arguments of the base package), conflicts can tell it doesn’t follow
  the superset principle. Additionally,
  [`dplyr::lag()`](https://dplyr.tidyverse.org/reference/lead-lag.html)
  fails to follow the superset principle, and is marked as a special
  case ([\#2](https://github.com/r-lib/conflicted/issues/2)).

- Functions that have moved between packages (i.e. functions with a call
  to `.Deprecated("pkg::foo")`) as the first element of the function
  body) will never generate conflicts.

- conflicted now listens for
  [`detach()`](https://rdrr.io/r/base/detach.html) events and removes
  conflicts that are removed by detaching a package
  ([\#5](https://github.com/r-lib/conflicted/issues/5))

### Minor improvements and bug fixes

- Error messages for infix functions and non-syntactic function names
  are improved ([\#14](https://github.com/r-lib/conflicted/issues/14))
