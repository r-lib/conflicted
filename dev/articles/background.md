# How conflicted works

## How it works

Loading conflicted creates a new “conflicted” environment that is
attached just after the global environment. This environment contains an
active binding for any object that is exported by multiple packages; the
active binding will throw an error message describing how to
disambiguate the name. The conflicted environment also contains bindings
for [`library()`](https://rdrr.io/r/base/library.html) and
[`require()`](https://rdrr.io/r/base/library.html) that suppress
conflict reporting and update the conflicted environment with any new
conflicts.

Thanks to [@krlmlr](https://github.com/krlmlr) for this neat idea! This
code was previously part of the experimental
[strict](https://github.com/hadley/strict) package, but I decided
improved conflict resolution is useful by itself and worth its own
package.

## Alternative approaches

It is worth comparing conflicted to [box](https://github.com/klmr/box)
and [import](https://github.com/rticulate/import). Both packages provide
strict alternatives to
[`library()`](https://rdrr.io/r/base/library.html), giving much finer
control over what functions are added to the search path.

``` r

# box expects you to either namespace all package functions or to load them explicitly
box::use(dplyr)
dplyr$filter(mtcars, cyl == 8)
# or:
box::use(dplyr[select, arrange, dplyr_filter = filter])
dplyr_filter(mtcars, cyl == 8)

# import expects you to explicitly load functions
import::from(dplyr, select, arrange, dplyr_filter = filter)
dplyr_filter(mtcars, cyl == 8)
```

These require more upfront work than conflicted, in return for greater
precision and control.

Since conflicted was created, base R has also improved its tools for
managing search path conflicts. See [the blog
post](https://developer.r-project.org/Blog/public/2019/03/19/managing-search-path-conflicts/)
by Luke Tierney for details. The main difference is that base R requires
up front conflict resolution of all functions when loading a package;
conflicted only reports problems as you use conflicted functions.
