# Finding, downloading and caching the AEC's files.
#
# Three rules hold throughout:
#   - "there is no such file" (404) and "the AEC did not answer" (a refusal, an
#     outage, a web page in place of the file) are different things, and are
#     reported as such.
#   - a download replaces the saved copy only once it is complete and is a CSV.
#   - a saved copy that is past its time limit is still used, with a warning
#     that gives its date, when the AEC cannot be reached.

aec_abort <- function(message, class, ..., .envir = parent.frame()) {
  cli::cli_abort(message, class = c(class, "readaec_error"), call = NULL, ...,
                 .envir = .envir)
}

# --- Options -----------------------------------------------------------------

aec_cache_dir <- function() {
  d <- getOption("readaec.cache_dir", default = tools::R_user_dir("readaec", "cache"))
  if (!is.character(d) || length(d) != 1L || is.na(d) || !nzchar(d)) {
    aec_abort("Option {.code readaec.cache_dir} must be the path of one folder.",
              "readaec_input_error")
  }
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

# How many hours a saved copy is used for. Results for a completed election
# rarely change, but the AEC revises files in place during and after a count.
# The default is 30 days.
aec_cache_ttl <- function() {
  ttl <- getOption("readaec.cache_ttl", default = 24 * 30)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    aec_abort(
      "Option {.code readaec.cache_ttl} must be a single non-negative number of hours.",
      "readaec_input_error"
    )
  }
  ttl
}

# TRUE if a saved copy exists and is younger than the time limit.
aec_cache_fresh <- function(path) {
  if (!file.exists(path)) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < aec_cache_ttl()
}

aec_base_url <- function() {
  url <- getOption("readaec.base_url", default = "https://results.aec.gov.au")
  if (!is.character(url) || length(url) != 1L || is.na(url) ||
      !grepl("^https?://", url)) {
    aec_abort(
      "Option {.code readaec.base_url} must be one web address starting with {.val https://}.",
      "readaec_input_error"
    )
  }
  sub("/+$", "", url)
}

# --- Requests ----------------------------------------------------------------

# The one place requests are built. httr2 sets no transfer timeout, so a server
# that accepts the connection and then stalls would hang the session. The curl
# options abort a connection that takes more than 20 seconds to open, or a
# transfer that moves less than 1 byte per second for 60 seconds, while letting
# slow but progressing downloads finish.
aec_request <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(
    req, "readaec R package (https://github.com/charlescoverdale/readaec)"
  )
  req <- httr2::req_options(
    req, connecttimeout = 20L, low_speed_limit = 1L, low_speed_time = 60L
  )
  req <- httr2::req_retry(
    req, max_tries = 3,
    # httr2 sleeps for as long as the server asks, which can be an hour. Report
    # a long wait and let the user choose.
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    }
  )
  # Statuses are reported by aec_download() in words
  httr2::req_error(req, is_error = function(resp) FALSE)
}

# TRUE if a downloaded body is a web page rather than a CSV. When the AEC takes
# a results file (or the whole results site) offline it redirects to its home
# page, which arrives as HTML with status 200. No AEC CSV starts with "<".
aec_is_html <- function(bytes) {
  start <- utils::head(bytes, 512L)
  start <- start[!start %in% as.raw(c(0xef, 0xbb, 0xbf, 0x09, 0x0a, 0x0d, 0x20))]
  length(start) > 0L && start[1L] == as.raw(0x3c)
}

# Ask the AEC for one file. Returns the bytes, or a list with `missing` (TRUE
# if there is no such file) and `reason`, in words.
aec_ask <- function(url) {
  resp <- tryCatch(httr2::req_perform(aec_request(url)), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- conditionMessage(if (is.null(resp$parent)) resp else resp$parent)
    cause <- strsplit(cause, "\n", fixed = TRUE)[[1L]][1L]
    return(list(missing = FALSE, reason = paste("The connection failed or stalled:", cause)))
  }
  status <- httr2::resp_status(resp)
  if (status %in% c(404L, 410L)) {
    return(list(missing = TRUE, reason = "The AEC has no such file (HTTP 404)."))
  }
  if (status == 403L) {
    return(list(missing = FALSE, reason = paste(
      "The AEC refused the request (HTTP 403).",
      "It turns away some networks, including GitHub's servers."
    )))
  }
  if (status != 200L) {
    return(list(missing = FALSE, reason = sprintf(
      "The AEC's results site answered with an error (HTTP %d).", status
    )))
  }
  if (!httr2::resp_has_body(resp)) {
    return(list(missing = FALSE, reason = "The AEC sent an empty reply."))
  }
  body <- httr2::resp_body_raw(resp)
  if (aec_is_html(body)) {
    return(list(missing = FALSE, reason = paste(
      "The AEC sent a web page instead of the file.",
      "It does this when its results site is offline."
    )))
  }
  body
}

# Write beside the final file, then move it there: an interrupted write never
# leaves half a file or destroys a good copy.
aec_cache_write <- function(body, path) {
  part <- tempfile(tmpdir = dirname(path), fileext = ".part")
  on.exit(unlink(part))
  writeBin(body, part)
  if (!file.rename(part, path)) file.copy(part, path, overwrite = TRUE)
}

# The folder of an event's files on the AEC's site. The oldest are kept apart.
aec_folder <- function(event_id) {
  if (event_id == 12246) "12246/results/Downloads" else paste0(event_id, "/Website/Downloads")
}

# The path of one AEC file on this computer, downloaded first if need be.
aec_download <- function(event_id, name, refresh = FALSE) {
  if (!is.logical(refresh) || length(refresh) != 1L || is.na(refresh)) {
    aec_abort("{.arg refresh} must be TRUE or FALSE.", "readaec_input_error")
  }
  file <- paste0(name, ".csv")
  path <- file.path(aec_cache_dir(), file)
  # Versions up to 0.2.1 could save a web page as if it were the CSV, so a
  # saved page counts as no copy at all
  have <- file.exists(path) && !aec_is_html(readBin(path, "raw", n = 512L))
  if (have && !refresh && aec_cache_fresh(path)) return(path)

  cli::cli_inform("Downloading {file} from the AEC.")
  url <- paste(aec_base_url(), aec_folder(event_id), file, sep = "/")
  got <- aec_ask(url)
  if (is.raw(got)) {
    aec_cache_write(got, path)
    return(path)
  }
  if (have && !refresh) {
    cli::cli_warn(c(
      "Using the copy of {file} saved on {format(file.info(path)$mtime, '%Y-%m-%d')}, because a new one could not be downloaded.",
      "x" = "{got$reason}"
    ), class = "readaec_old_copy")
    return(path)
  }
  aec_abort(c(
    "Could not download {file} from the AEC.",
    "x" = "{got$reason}",
    if (!got$missing) c("i" = "Try again later. If the AEC's results site stays offline, see {.code ?readaec}."),
    "i" = "Address: {.url {url}}"
  ), if (got$missing) "readaec_missing" else "readaec_offline")
}

# --- Cache -------------------------------------------------------------------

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
#' Deletes the files that readaec has saved on this computer. The next call
#' downloads them again.
#'
#' A saved file is used for 30 days and then downloaded again. Set
#' `options(readaec.cache_ttl = )` to a different number of hours to change
#' this, or pass `refresh = TRUE` to any download function to force a fresh
#' copy. The folder can be changed with `options(readaec.cache_dir = )`.
#'
#' In a folder set with `options(readaec.cache_dir = )`, only files that
#' readaec downloaded are deleted. Anything else there is left alone.
#'
#' Think before clearing the cache while the AEC's results site is offline:
#' the saved copies are what the package falls back on.
#'
#' @return Invisibly returns `NULL`. Called for its side effect of deleting
#'   saved files.
#'
#' @export
#' @examples
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' clear_cache()
#' options(op)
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
