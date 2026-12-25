# Utilities ---------------------------------------------------------------

#' @keywords internal
aec_cache_dir <- function() {
  d <- getOption("readaec.cache_dir", default = tools::R_user_dir("readaec", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

# Cache lifetime in hours, from the readaec.cache_ttl option. Cache files are
# keyed on the AEC event ID, and results for a completed election rarely
# change, but the AEC revises files in place during and after a count (and
# by-election files are published while counting), so a cached copy older
# than this is fetched again. The default is 30 days.
aec_cache_ttl <- function() {
  ttl <- getOption("readaec.cache_ttl", default = 24 * 30)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort(
      "Option {.code readaec.cache_ttl} must be a single non-negative number of hours."
    )
  }
  ttl
}

# TRUE if a cache file exists and is younger than the cache TTL.
aec_cache_fresh <- function(path) {
  if (!file.exists(path)) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < aec_cache_ttl()
}

# TRUE if a downloaded body is a web page rather than a CSV. When the AEC takes
# a results file (or the whole results host) offline it redirects to its home
# page, which arrives as HTML with status 200. No AEC CSV starts with "<".
aec_is_html <- function(bytes) {
  start <- utils::head(bytes, 512L)
  start <- start[!start %in% as.raw(c(0xef, 0xbb, 0xbf, 0x09, 0x0a, 0x0d, 0x20))]
  length(start) > 0L && start[1L] == as.raw(0x3c)
}

#' Build a request to the AEC
#'
#' The one place requests are built. httr2 sets no transfer timeout, so a
#' server that accepts the connection and then stalls would hang the session
#' indefinitely. The curl options abort a connection that takes more than 20
#' seconds to open, or a transfer that moves less than 1 byte per second for
#' 60 seconds, while letting slow but progressing downloads finish.
#'
#' @keywords internal
aec_request <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(
    req, "readaec R package (https://github.com/charlescoverdale/readaec)"
  )
  req <- httr2::req_options(
    req, connecttimeout = 20L, low_speed_limit = 1L, low_speed_time = 60L
  )
  req <- httr2::req_retry(req, max_tries = 3)
  # Disable httr2's default error-on-4xx/5xx so we can report the status
  # code with a readable message instead of a raw httr2 condition
  httr2::req_error(req, is_error = function(resp) FALSE)
}

#' Download a file from the AEC, with caching
#'
#' Downloads are written to a temporary file first and only moved into the
#' cache once complete, so a failed download never leaves a corrupt file
#' behind. A web page sent in place of a CSV is an error and is never cached.
#' Requests identify the package, retry on transient failures, and
#' report HTTP errors with the status code.
#'
#' @keywords internal
aec_download <- function(url, basename, refresh = FALSE) {
  cache_file <- file.path(aec_cache_dir(), basename)

  # Versions up to 0.2.1 could cache a web page as if it were the CSV, so a
  # cached page is fetched again whatever its age
  cached <- !refresh && aec_cache_fresh(cache_file) &&
    !aec_is_html(readBin(cache_file, "raw", n = 512L))

  if (cached) {
    cli::cli_inform("Loading from cache: {basename}")
  } else {
    cli::cli_inform("Downloading from AEC: {basename}")
    resp <- tryCatch(
      httr2::req_perform(aec_request(url)),
      httr2_failure = function(e) {
        cli::cli_abort(
          c(
            "Failed to download {basename} from the AEC.",
            "i" = "The connection failed or stalled: {conditionMessage(e)}",
            "i" = "URL: {.url {url}}"
          ),
          parent = e
        )
      }
    )

    if (httr2::resp_status(resp) != 200) {
      cli::cli_abort(
        "Failed to download {basename} (HTTP {httr2::resp_status(resp)})."
      )
    }

    body <- httr2::resp_body_raw(resp)
    if (aec_is_html(body)) {
      cli::cli_abort(
        c(
          "The AEC returned a web page instead of {basename}.",
          "i" = "The AEC results site may be temporarily offline, or the file may have moved. Try again later.",
          "i" = "URL: {.url {url}}"
        )
      )
    }

    tmp <- tempfile(tmpdir = aec_cache_dir(), fileext = ".part")
    writeBin(body, tmp)
    file.rename(tmp, cache_file)
  }

  # AEC CSVs have a metadata header row — skip it. Guess column types from
  # the whole file: some AEC files (e.g. polling places) only reveal a
  # column's true type thousands of rows in
  readr::read_csv(cache_file, skip = 1, show_col_types = FALSE,
                  guess_max = Inf)
}

#' @keywords internal
aec_fetch <- function(event_id, filename, refresh = FALSE) {
  aec_download(
    url = aec_url(event_id, filename),
    basename = paste0(filename, "-", event_id, ".csv"),
    refresh = refresh
  )
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(readaec.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count.
.aec_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("readaec", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- paste0(
    "^([A-Za-z]+Download-[0-9]+(-[A-Z]+)?\\.csv|",
    "file[0-9a-f]+\\.part)$"
  )
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.aec_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.aec_cache_files(dir))))
}

#' Clear the local AEC data cache
#'
#' Deletes all files downloaded and cached by readaec. The next function call
#' will re-download fresh data from the AEC.
#'
#' Cached files are reused for 30 days and then downloaded again. Set
#' `options(readaec.cache_ttl = )` to a different number of hours to change
#' this, or pass `refresh = TRUE` to any download function to force a fresh
#' copy. The cache location can be changed with `options(readaec.cache_dir = )`.
#'
#' In a folder set with `options(readaec.cache_dir = )`, only files that
#' readaec downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly returns `NULL`. Called for its side effect of deleting
#'   cached files.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' clear_cache()
#' options(op)
#' }
clear_cache <- function() {
  d <- aec_cache_dir()
  files <- .aec_cache_files(d)
  others <- .aec_cache_others(d)
  file.remove(files)
  cli::cli_inform("Cleared {length(files)} cached file{?s}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(NULL)
}
