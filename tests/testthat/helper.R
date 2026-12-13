local_load_all <- function(path, ..., frame = parent.frame()) {
  pkg <- pkgload::pkg_name(path)

  pkgload::load_all(path, ..., quiet = TRUE)
  defer(pkgload::unload(pkg), env = frame)
}

local_prefs <- function(frame = parent.frame()) {
  defer(prefs_reset(), env = frame)
}

conflicted_lib <- new.env(parent = emptyenv())
local_installed_conflicted <- function() {
  if (nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))) {
    return(NULL)
  }

  if (is.null(conflicted_lib$path)) {
    conflicted_lib$path <- tempfile("conflicted-lib-")
    dir.create(conflicted_lib$path)

    install.packages(
      pkgload::pkg_path(),
      lib = conflicted_lib$path,
      repos = NULL,
      type = "source",
      dependencies = FALSE,
      quiet = TRUE,
      INSTALL_opts = c(
        "--no-docs",
        "--no-html",
        "--no-help",
        "--no-byte-compile",
        "--no-test-load"
      )
    )
  }

  conflicted_lib$path
}
