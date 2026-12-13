.onLoad <- function(...) {
  has_moved <<- memoise::memoise(has_moved)

  register_attach_hooks()
}

.onAttach <- function(...) {
  conflicts_register()
  register_detach_hooks()
}

# This should really be done on .onDetach(), but because it's called inside of
# detach() it messes up the computation of `pos` inside of `detach()` and it
# detaches the wrong environment.
.onUnload <- function(...) {
  conflicts_reset()
}

# Hooks ----------------------------------------------------------------------
# Hooks are left in place; they're no-ops once .conflicts is gone and it's
# relatively rare to detach and reattach packages.

register_attach_hooks <- function() {
  # If conflicted is called from inside .Rprofile, default packages
  # are probably not attached, so we make sure re-register once they are
  pending <- setdiff(getOption("defaultPackages"), .packages())
  lapply(pending, \(pkg) register_attach_hook(pkg))
  invisible()
}

register_attach_hook <- function(pkg) {
  setHook(packageEvent(pkg, "attach"), \(...) {
    if (conflicts_attached()) {
      conflicts_register()
    }
  })
}

register_detach_hooks <- function(pkgs = pkgs_attached()) {
  pkgs <- setdiff(pkgs, c("base", "conflicted"))
  lapply(pkgs, \(pkg) register_detach_hook(pkg))
  invisible()
}

register_detach_hook <- function(pkg) {
  setHook(
    packageEvent(pkg, "detach"),
    function(...) {
      # Called before the package is removed from the search path
      remaining <- setdiff(pkgs_attached(), pkg)
      if (conflicts_attached()) {
        conflicts_register(remaining)
      }
    }
  )
}
