# The tests read small extracts of the AEC's own files, cut by
# data-raw/test_fixtures.R, from a folder that stands in for the saved files.
# Nothing is downloaded: any request that gets out is an error.
local_aec_files <- function(env = parent.frame()) {
  dir <- local_empty_cache(env)
  file.copy(list.files(test_path("fixtures"), full.names = TRUE), dir)
  options(readaec.cache_ttl = Inf)
  httr2::local_mocked_responses(function(req) stop("a test tried to download ", req$url), env = env)
  invisible(dir)
}

local_empty_cache <- function(env = parent.frame()) {
  dir <- tempfile("readaec-")
  dir.create(dir)
  old <- options(readaec.cache_dir = dir, readaec.cache_ttl = NULL, readaec.base_url = NULL)
  do.call(on.exit, list(bquote({
    options(.(old))
    unlink(.(dir), recursive = TRUE)
  }), add = TRUE), envir = env)
  dir
}
