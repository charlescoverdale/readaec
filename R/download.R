# Finding, downloading and saving the AEC's files.
#
# Three rules hold throughout:
#   - "there is no such file" (404) and "the AEC did not answer" (a refusal, an
#     outage, a web page in place of the file) are different things, and are
#     reported as such.
#   - a download replaces the saved copy only once it is complete and is one of
#     the AEC's tables.
#   - a saved copy that is past its time limit is still used, with a warning
#     that gives its date, when the AEC cannot be reached.

aec_abort <- function(message, class, .envir = parent.frame()) {
  cli::cli_abort(message, class = c(class, "readaec_error"), call = NULL, .envir = .envir)
}

# --- Options -----------------------------------------------------------------

AEC_SITE <- "https://results.aec.gov.au"
AEC_ARCHIVE <- "https://web.archive.org/web/2026id_/https://results.aec.gov.au"

aec_cache_dir <- function() {
  d <- getOption("readaec.cache_dir", default = tools::R_user_dir("readaec", "cache"))
  if (!is.character(d) || length(d) != 1L || is.na(d) || !nzchar(d)) {
    aec_abort("Option {.code readaec.cache_dir} must be the path of one folder.",
              "readaec_input_error")
  }
  if (!dir.exists(d) && !dir.create(d, recursive = TRUE, showWarnings = FALSE)) {
    aec_abort(c(
      "Could not create the folder for saved files, {.path {d}}.",
      "i" = "Choose another with {.code options(readaec.cache_dir = \"path\")}."
    ), "readaec_input_error")
  }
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

aec_base_url <- function() {
  url <- getOption("readaec.base_url", default = AEC_SITE)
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
  # Up to three tries, a few seconds apart, and none after the first minute
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 60, retry_on_failure = TRUE,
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

# Why a file is not one of the AEC's tables, in words, or NULL if it is one.
# `bytes` is the file or the start of it. When the AEC takes its results site
# offline it sends every visitor to its home page, which arrives as HTML with
# status 200.
aec_not_a_table <- function(bytes) {
  bytes <- utils::head(bytes, 8192L)
  if (any(bytes == as.raw(0))) return("What arrived is not a CSV file.")
  # Some of the AEC's files start with a byte order mark
  if (identical(utils::head(bytes, 3L), as.raw(c(0xef, 0xbb, 0xbf)))) bytes <- bytes[-(1:3)]
  lines <- strsplit(rawToChar(bytes), "\r?\n", useBytes = TRUE)[[1L]]
  lines <- lines[grepl("[^[:space:]]", lines, useBytes = TRUE)]
  if (!length(lines)) return("The file is empty.")
  if (grepl("^[[:space:]]*<", lines[1L], useBytes = TRUE)) {
    return(paste("A web page arrived in place of the file.",
                 "The AEC does this when its results site is offline."))
  }
  # A line that describes the file, the column names, then the rows
  names_at <- grep(AEC_HEADINGS, utils::head(lines, 2L), ignore.case = TRUE, useBytes = TRUE)
  if (!length(names_at)) return("What arrived is not one of the AEC's tables.")
  if (length(lines) == names_at[1L]) return("The file has column names and no rows.")
  NULL
}

# Every AEC table has one of these among its column names
AEC_HEADINGS <- "(^|,)\"?(StateAb|DivisionID)\"?(,|$)"

# Ask for one file. Returns the bytes, or a list with `missing` (TRUE if there
# is no such file) and `reason`, in words.
aec_ask <- function(url) {
  resp <- tryCatch(httr2::req_perform(aec_request(url)), error = function(e) e)
  if (inherits(resp, "error")) {
    cause <- conditionMessage(if (is.null(resp$parent)) resp else resp$parent)
    cause <- strsplit(cause, "\n", fixed = TRUE)[[1L]][1L]
    return(list(missing = FALSE, reason = paste("The connection failed or stalled:", cause)))
  }
  status <- httr2::resp_status(resp)
  if (status %in% c(404L, 410L)) {
    return(list(missing = TRUE, reason = sprintf("There is no such file (HTTP %d).", status)))
  }
  if (status == 403L) {
    return(list(missing = FALSE, reason = paste(
      "The request was refused (HTTP 403).",
      "The AEC turns away some networks, including GitHub's servers."
    )))
  }
  if (status != 200L) {
    return(list(missing = FALSE, reason = sprintf("The site answered with an error (HTTP %d).", status)))
  }
  if (!httr2::resp_has_body(resp)) {
    return(list(missing = FALSE, reason = "The site sent an empty reply."))
  }
  body <- httr2::resp_body_raw(resp)
  wrong <- aec_not_a_table(body)
  # Every AEC file ends with a new line. readr would drop half a line at the end
  # without a word, and totals would be too small
  if (is.null(wrong) && body[length(body)] != as.raw(0x0a)) {
    wrong <- "The file was cut short: its last line is not complete."
  }
  if (is.null(wrong)) body else list(missing = FALSE, reason = wrong)
}

# Write beside the final file, then move it there: an interrupted write never
# leaves half a file or destroys a good copy.
aec_cache_write <- function(body, path) {
  part <- tempfile(tmpdir = dirname(path), fileext = ".part")
  on.exit(unlink(part))
  writeBin(body, part)
  if (!suppressWarnings(file.rename(part, path)) && !file.copy(part, path, overwrite = TRUE)) {
    aec_abort("Could not save the downloaded file as {.path {path}}.", "readaec_offline")
  }
}

# The folder of an election's files on the AEC's site. The oldest are kept apart.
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
  have <- file.exists(path) && is.null(aec_not_a_table(readBin(path, "raw", n = 8192L)))
  saved <- file.info(path)$mtime
  age <- as.numeric(difftime(Sys.time(), saved, units = "hours"))
  if (have && !refresh && age < aec_cache_ttl()) return(path)

  site <- aec_base_url()
  url <- paste(site, aec_folder(event_id), file, sep = "/")
  cli::cli_inform("Downloading {file}")
  got <- aec_ask(url)
  if (is.raw(got)) {
    aec_cache_write(got, path)
    return(path)
  }

  day <- format(saved, "%Y-%m-%d")
  if (have && !refresh) {
    cli::cli_warn(c(
      "Using the copy of {file} saved on {day}, because a new one could not be downloaded.",
      "x" = "{got$reason}"
    ), class = "readaec_old_copy")
    return(path)
  }
  advice <- if (have) {
    "There is a copy from {day} on this computer. To use it, leave out {.code refresh = TRUE}."
  } else if (site != AEC_SITE) {
    "To go back to the AEC's own site, run {.code options(readaec.base_url = NULL)}."
  } else if (got$missing) {
    "If the AEC has moved its files, please say so at {.url {AEC_ISSUES}}."
  } else {
    "Try again later, or read the Internet Archive's copy: {.code options(readaec.base_url = \"{AEC_ARCHIVE}\")}"
  }
  aec_abort(c(
    "Could not download {file}.",
    "x" = "{got$reason}",
    "i" = advice,
    "i" = "Address: {.url {url}}"
  ), if (got$missing) "readaec_missing" else "readaec_offline")
}

AEC_ISSUES <- "https://github.com/charlescoverdale/readaec/issues"

# --- Saved files -------------------------------------------------------------

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(readaec.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count.
aec_saved_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("readaec", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- "^([A-Za-z]+Download-[0-9]+(-[A-Z]+)?\\.csv|file[0-9a-f]+\\.part)$"
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

#' Delete the saved AEC files
#'
#' Deletes the files that readaec has saved on this computer. The next call
#' downloads them again.
#'
#' A saved file is used for 30 days and then downloaded again. Set
#' `options(readaec.cache_ttl = )` to a different number of hours to change
#' this, or pass `refresh = TRUE` to any function that downloads to get a new
#' copy now. The folder can be changed with `options(readaec.cache_dir = )`.
#' In a folder of your own, only files that readaec downloaded are deleted.
#'
#' Think before deleting them while the AEC's results site is offline: the saved
#' copies are what the package falls back on.
#'
#' @return Nothing. It says how many files were deleted.
#'
#' @export
#' @examples
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' clear_cache()
#' options(op)
clear_cache <- function() {
  dir <- aec_cache_dir()
  files <- aec_saved_files(dir)
  deleted <- sum(file.remove(files))
  cli::cli_inform("Deleted {deleted} saved file{?s}.")
  others <- length(setdiff(list.files(dir), basename(files)))
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(NULL)
}
