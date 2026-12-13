.onLoad <- function(...) {
  has_moved <<- memoise::memoise(has_moved)

  # Default packages attach after .Rprofile, via base::require() which
  # bypasses our shims, so rebuild as each remaining one attaches.
  pending <- setdiff(getOption("defaultPackages"), .packages())
  for (pkg in pending) {
    setHook(packageEvent(pkg, "attach"), \(...) conflicts_refresh())
  }
}

.onAttach <- function(...) {
  conflicts_register()
  conflicts_register_detach_hooks()
}

# This should really be done on .onDetach(), but because it's called inside of
# detach() it messes up the computation of `pos` inside of `detach()` and it
# detaches the wrong environment. Hooks are left in place; they're no-ops once
# .conflicts is gone.
.onUnload <- function(...) {
  conflicts_reset()
}

conflicts_register_detach_hooks <- function(pkgs = pkgs_attached()) {
  pkgs <- setdiff(pkgs, c("base", "conflicted"))
  lapply(pkgs, function(pkg) {
    # Called before the package is removed from the search path
    hook <- \(...) conflicts_refresh(setdiff(pkgs_attached(), pkg))
    setHook(packageEvent(pkg, "detach"), hook)
  })
  invisible()
}

conflicts_refresh <- function(pkgs = pkgs_attached()) {
  if (conflicts_attached()) {
    conflicts_register(pkgs)
  }
}
