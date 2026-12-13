local_load_all <- function(path, ..., frame = parent.frame()) {
  pkg <- pkgload::pkg_name(path)

  pkgload::load_all(path, ..., quiet = TRUE)
  defer(pkgload::unload(pkg), env = frame)
}

local_prefs <- function(frame = parent.frame()) {
  defer(prefs_reset(), env = frame)
}
