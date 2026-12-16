# lessR (4.5.7)

* Email: <mailto:gerbing@pdx.edu>
* GitHub mirror: <https://github.com/cran/lessR>

Run `revdepcheck::cloud_details(, "lessR")` for more info

## Newly broken

*   checking whether package ‘lessR’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/lessR/new/lessR.Rcheck/00install.out’ for details.
     ```

## Installation

### Devel

```
* installing *source* package ‘lessR’ ...
** this is package ‘lessR’ version ‘4.5.7’
** package ‘lessR’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
...
** installing vignettes
** testing if installed package can be loaded from temporary location
Error: package or namespace load failed for ‘lessR’:
 .onLoad failed in loadNamespace() for 'lessR', details:
  call: conflicted::conflict_prefer("style", "lessR", quiet = TRUE)
  error: lessR is not installed.
Error: loading failed
Execution halted
ERROR: loading failed
* removing ‘/tmp/workdir/lessR/new/lessR.Rcheck/lessR’


```
### CRAN

```
* installing *source* package ‘lessR’ ...
** this is package ‘lessR’ version ‘4.5.7’
** package ‘lessR’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
** building package indices
** installing vignettes
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (lessR)


```
# tidymodels (1.5.0)

* GitHub: <https://github.com/tidymodels/tidymodels>
* Email: <mailto:max@posit.co>
* GitHub mirror: <https://github.com/cran/tidymodels>

Run `revdepcheck::cloud_details(, "tidymodels")` for more info

## Newly broken

*   checking examples ... ERROR
     ```
     Running examples in ‘tidymodels-Ex.R’ failed
     The error most likely occurred in:
     
     > ### Name: tidymodels_prefer
     > ### Title: Resolve conflicts between tidymodels packages and others
     > ### Aliases: tidymodels_prefer
     > 
     > ### ** Examples
     > 
     > tidymodels_prefer(quiet = FALSE)
     Execution halted
     ```

