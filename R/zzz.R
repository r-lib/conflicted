.onLoad <- function(...) {
  has_moved <<- memoise::memoise(has_moved)
}

.onAttach <- function(...) {
  conflicts_register()
  conflicts_register_detach()
}

conflicts_register_detach <- function(pkgs = pkgs_attached()) {
  pkgs <- setdiff(pkgs, c("base", "conflicted"))

  lapply(pkgs, function(pkg) {
    on_detach(pkg, \() conflicts_remove(pkg))
  })
}

# This should really be done on .onDetach(), but because it's called inside of
# detach() it messes up the computation of `pos` inside of `detach()` and it
# detaches the wrong environment
.onUnload <- function(...) {
  conflicts_remove_startup_hooks()
  conflicts_reset()
}
