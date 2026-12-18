shims_bind <- function(env = caller_env(), conflicts = list()) {
  env_bind(
    env,
    library = shim_library_3_6,
    require = shim_require_3_6,
    !!!help_shims(env, conflicts)
  )
}

# library -----------------------------------------------------------------

shim_library_3_6 <- function(
  package,
  help,
  pos = 2,
  lib.loc = NULL,
  character.only = FALSE,
  logical.return = FALSE,
  warn.conflicts,
  quietly = FALSE,
  verbose = getOption("verbose"),
  mask.ok,
  exclude,
  include.only,
  attach.required = missing(include.only)
) {
  if (!missing(package)) {
    package <- package_name(enquo(package), character.only = character.only)

    conflicts_reset()
    defer(conflicts_register())
    register_detach_hook(package)
    local_conflicts_policy()

    library(
      package,
      pos = pos,
      lib.loc = lib.loc,
      character.only = TRUE,
      logical.return = logical.return,
      warn.conflicts = FALSE,
      quietly = quietly,
      verbose = verbose,
      mask.ok = mask.ok,
      exclude = exclude,
      include.only = include.only,
      attach.required = attach.required
    )
  } else if (!missing(help)) {
    help <- package_name(enquo(help), character.only = character.only)
    library(
      help = help,
      character.only = TRUE
    )
  } else {
    library(
      lib.loc = lib.loc,
      logical.return = logical.return
    )
  }
}

# require -----------------------------------------------------------------

shim_require_3_6 <- function(
  package,
  lib.loc = NULL,
  quietly = FALSE,
  warn.conflicts,
  character.only = FALSE,
  mask.ok,
  exclude,
  include.only,
  attach.required = missing(include.only)
) {
  package <- package_name(enquo(package), character.only = character.only)

  conflicts_reset()
  defer(conflicts_register())
  register_detach_hook(package)
  local_conflicts_policy()

  require(
    package,
    lib.loc = lib.loc,
    quietly = quietly,
    warn.conflicts = FALSE,
    character.only = TRUE,
    mask.ok = mask.ok,
    exclude = exclude,
    include.only = include.only,
    attach.required = attach.required
  )
}

# Helpers -----------------------------------------------------------------

# Packages attached via Depends don't inherit warn.conflicts (#113).
local_conflicts_policy <- function(frame = caller_env()) {
  policy <- policy_silence(getOption("conflicts.policy"))
  if (!is.null(policy)) {
    local_options(conflicts.policy = policy, .frame = frame)
  }
}

# Returns NULL if the policy should be left alone
policy_silence <- function(policy) {
  if (is.null(policy)) {
    list(warn = FALSE)
  } else if (is.list(policy) && is.null(policy$warn)) {
    policy$warn <- FALSE
    policy
  }
}

package_name <- function(package, character.only = FALSE) {
  if (!character.only) {
    package <- as.character(quo_squash(package))
  } else {
    package <- eval_tidy(package)
  }

  if (!is.character(package) || length(package) != 1L) {
    cli::cli_abort("{.arg package} must be character vector of length 1.")
  }
  if (is.na(package) || (package == "")) {
    cli::cli_abort("{.arg package} must not be NA or ''.")
  }

  package
}

# help --------------------------------------------------------------------

help_shims <- function(env, conflicts) {
  # Drop conflicts that were resolved automatically, e.g. by the superset rule
  conflicts <- conflicts[lengths(conflicts) > 0]

  # Forward to whatever is next on the search path (e.g. pkgload's dev shims)
  next_fun <- function(name) {
    get(name, envir = parent.env(env), mode = "function")
  }

  shim_help <- function(topic, package = NULL, ...) {
    name <- help_topic(substitute(topic))
    if (!missing(package) || is.null(name) || !has_name(conflicts, name)) {
      call <- sys.call()
      call[[1]] <- next_fun("help")
      return(eval(call, parent.frame()))
    }
    # Like utils::help(), prefer a character value to the unevaluated name.
    value <- tryCatch(topic, error = \(e) NULL)
    if (is_string(value)) {
      name <- value
      if (!has_name(conflicts, name)) {
        return(next_fun("help")((name), ...))
      }
    }
    help_conflicted(name, conflicts[[name]], ...)
  }

  shim_question <- function(e1, e2) {
    topic <- if (missing(e2)) help_topic(substitute(e1))
    if (is.null(topic) || !has_name(conflicts, topic)) {
      call <- sys.call()
      call[[1]] <- next_fun("?")
      return(eval(call, parent.frame()))
    }
    help_conflicted(topic, conflicts[[topic]])
  }

  list(help = shim_help, `?` = shim_question)
}

help_topic <- function(expr) {
  if (is_symbol(expr)) {
    as_string(expr)
  } else if (is_string(expr)) {
    expr
  } else {
    NULL
  }
}

help_conflicted <- function(topic, pkgs, ...) {
  # `pkgs` has preferences applied, so the first is the one that would be used
  utils::help((topic), package = (pkgs[[1]]), ...)
}
