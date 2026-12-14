local_help_shims <- function(conflicts) {
  env <- new_environment(parent = globalenv())
  env_bind(env, !!!help_shims(env, conflicts))
  env
}

help_pkgs <- function(h) {
  basename(dirname(dirname(unclass(h))))
}
