local_installed_conflicted <- function(frame = parent.frame()) {
  if (nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))) {
    return(NULL)
  }

  lib <- tempfile("conflicted-lib-")
  dir.create(lib)
  defer(unlink(lib, recursive = TRUE), env = frame)

  install.packages(
    pkgload::pkg_path(),
    lib = lib,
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

  lib
}
