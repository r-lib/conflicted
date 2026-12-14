.onLoad <- function(...) {
  has_moved <<- memoise::memoise(has_moved)

  register_attach_hooks()
}

.onAttach <- function(...) {
  conflicts_policy_set()
  conflicts_register()
  register_detach_hooks()
}

# This should really be done on .onDetach(), but because it's called inside of
# detach() it messes up the computation of `pos` inside of `detach()` and it
# detaches the wrong environment.
.onUnload <- function(...) {
  conflicts_reset()
  conflicts_policy_restore()
}

# conflicts.policy -------------------------------------------------------------
# conflicted reports conflicts when they're used, so base R's attach-time
# warnings are redundant. The shim silences the top-level library() call, but
# packages attached via Depends need the global option (#113).

the <- new.env(parent = emptyenv())

# Returns NULL if the policy should be left alone
policy_silence <- function(policy) {
  if (is.null(policy)) {
    list(warn = FALSE)
  } else if (is.list(policy) && is.null(policy$warn)) {
    policy$warn <- FALSE
    policy
  }
}

conflicts_policy_set <- function() {
  new <- policy_silence(getOption("conflicts.policy"))
  if (!is.null(new)) {
    old <- options(conflicts.policy = new)[[1]]
    the$policy <- list(old = old, new = new)
  }
  invisible()
}

conflicts_policy_restore <- function() {
  # Only restore if no one has changed the option since we set it
  if (!is.null(the$policy)) {
    if (identical(getOption("conflicts.policy"), the$policy$new)) {
      options(conflicts.policy = the$policy$old)
    }
    the$policy <- NULL
  }
  invisible()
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
  setHook(packageEvent(pkg, "attach"), function(...) {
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
  setHook(packageEvent(pkg, "detach"), function(...) {
    # Called before the package is removed from the search path
    remaining <- setdiff(pkgs_attached(), pkg)
    if (conflicts_attached()) {
      conflicts_register(remaining)
    }
  })
}
