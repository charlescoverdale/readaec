# The tests read small extracts of the AEC's own files, cut by
# data-raw/test_fixtures.R, from a folder that stands in for the cache. Nothing
# is downloaded: any request that gets out is an error.
local_aec_files <- function(env = parent.frame()) {
  dir <- withr_free_tempdir(env)
  file.copy(list.files(test_path("fixtures"), full.names = TRUE), dir)
  local_options_free(list(
    readaec.cache_dir = dir, readaec.cache_ttl = Inf, readaec.base_url = NULL
  ), env)
  httr2::local_mocked_responses(function(req) stop("a test tried to download ", req$url), env = env)
  invisible(dir)
}

local_empty_cache <- function(env = parent.frame()) {
  dir <- withr_free_tempdir(env)
  local_options_free(list(
    readaec.cache_dir = dir, readaec.cache_ttl = NULL, readaec.base_url = NULL
  ), env)
  dir
}

# Small stand-ins for withr, to keep the package's list of dependencies short
withr_free_tempdir <- function(env) {
  dir <- tempfile("readaec-")
  dir.create(dir)
  do.call(on.exit, list(bquote(unlink(.(dir), recursive = TRUE)), add = TRUE), envir = env)
  dir
}
local_options_free <- function(new, env) {
  old <- options(new)
  do.call(on.exit, list(bquote(options(.(old))), add = TRUE), envir = env)
}

csv_reply <- function(...) {
  httr2::response(200L, headers = "Content-Type: application/octet-stream",
                  body = charToRaw(paste0(c(...), "\n", collapse = "")))
}
