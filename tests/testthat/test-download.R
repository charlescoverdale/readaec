# Getting files: what is asked for, what is kept, and what is said when it fails.

one <- "HouseTurnoutByDivisionDownload-27966"
old_text <- c("meta", "DivisionID,DivisionNm", "1,Old")
new_text <- c("meta", "DivisionID,DivisionNm", "2,New")

test_that("a file is asked for at the AEC's address and kept", {
  dir <- local_empty_cache()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    csv_reply(new_text)
  })
  path <- suppressMessages(aec_download(27966, one))
  expect_identical(asked, paste0(
    "https://results.aec.gov.au/27966/Website/Downloads/", one, ".csv"
  ))
  expect_identical(readLines(path), new_text)
  expect_identical(list.files(dir), paste0(one, ".csv"))
  # A second call does not ask again
  aec_download(27966, one)
  expect_length(asked, 1L)
  # unless told to
  suppressMessages(aec_download(27966, one, refresh = TRUE))
  expect_length(asked, 2L)
})

test_that("the 2004 files are asked for in their own folder", {
  local_empty_cache()
  asked <- NULL
  httr2::local_mocked_responses(function(req) {
    asked <<- req$url
    csv_reply(new_text)
  })
  suppressMessages(aec_download(12246, "HouseTppByDivisionDownload-12246"))
  expect_identical(
    asked,
    "https://results.aec.gov.au/12246/results/Downloads/HouseTppByDivisionDownload-12246.csv"
  )
})

test_that("the address can be changed to a copy of the AEC's site", {
  local_empty_cache()
  local_options_free(list(readaec.base_url = "https://example.org/copy/"), environment())
  asked <- NULL
  httr2::local_mocked_responses(function(req) {
    asked <<- req$url
    csv_reply(new_text)
  })
  suppressMessages(aec_download(27966, one))
  expect_identical(asked, paste0("https://example.org/copy/27966/Website/Downloads/", one, ".csv"))
  options(readaec.base_url = "example.org")
  expect_error(aec_download(27966, one, refresh = TRUE), "base_url", class = "readaec_input_error")
})

test_that("a saved copy is downloaded again once it is past its time limit", {
  dir <- local_empty_cache()
  f <- file.path(dir, paste0(one, ".csv"))
  writeLines(old_text, f)
  Sys.setFileTime(f, Sys.time() - 31 * 24 * 3600)
  httr2::local_mocked_responses(function(req) csv_reply(new_text))
  path <- suppressMessages(aec_download(27966, one))
  expect_identical(readLines(path), new_text)
  expect_true(aec_cache_fresh(f))
})

test_that("readaec.cache_ttl sets the time limit", {
  dir <- local_empty_cache()
  f <- file.path(dir, paste0(one, ".csv"))
  writeLines(old_text, f)
  Sys.setFileTime(f, Sys.time() - 2 * 3600)
  expect_true(aec_cache_fresh(f))
  options(readaec.cache_ttl = 1)
  expect_false(aec_cache_fresh(f))
  for (bad in list(-1, "a day", NA_real_, c(1, 2))) {
    options(readaec.cache_ttl = bad)
    expect_error(aec_cache_fresh(f), "non-negative", class = "readaec_input_error")
  }
})

# On 24 December 2026 the AEC began to send its home page in place of every
# results file, with status 200.
home_page <- c(as.raw(c(0xef, 0xbb, 0xbf)),
               charToRaw("<!DOCTYPE html>\n<html>\n<title>AEC</title>\n"))

failures <- list(
  "a web page" = list(
    reply = function(req) httr2::response(200L, body = home_page),
    says = "web page instead of the file"
  ),
  "no file" = list(
    reply = function(req) httr2::response(404L),
    says = "no such file"
  ),
  "a refusal" = list(
    reply = function(req) httr2::response(403L),
    says = "refused"
  ),
  "a broken server" = list(
    reply = function(req) httr2::response(500L),
    says = "HTTP 500"
  ),
  "nothing" = list(
    reply = function(req) httr2::response(200L),
    says = "empty reply"
  ),
  "a lost connection" = list(
    reply = function(req) stop(structure(
      class = c("httr2_failure", "error", "condition"),
      list(message = "Timeout was reached", call = NULL)
    )),
    says = "Timeout was reached"
  )
)

for (what in names(failures)) {
  local({
    case <- failures[[what]]
    class <- if (what == "no file") "readaec_missing" else "readaec_offline"

    test_that(paste("with no saved copy,", what, "is an error and nothing is kept"), {
      dir <- local_empty_cache()
      httr2::local_mocked_responses(case$reply)
      expect_error(suppressMessages(aec_download(27966, one)), case$says, class = class)
      expect_length(list.files(dir), 0L)
    })

    test_that(paste("with an old copy,", what, "leaves it in use and says so"), {
      dir <- local_empty_cache()
      f <- file.path(dir, paste0(one, ".csv"))
      writeLines(old_text, f)
      Sys.setFileTime(f, as.POSIXct("2026-01-02 12:00", tz = "UTC"))
      httr2::local_mocked_responses(case$reply)
      expect_warning(
        path <- suppressMessages(aec_download(27966, one)),
        "saved on 2026-01-02", class = "readaec_old_copy"
      )
      expect_identical(readLines(path), old_text)
      # A copy that was asked to be replaced is not passed off as new
      expect_error(
        suppressMessages(aec_download(27966, one, refresh = TRUE)), case$says, class = class
      )
      expect_identical(readLines(f), old_text)
    })
  })
}

test_that("a web page saved by an earlier version is not used", {
  dir <- local_empty_cache()
  f <- file.path(dir, paste0(one, ".csv"))
  writeBin(home_page, f)
  httr2::local_mocked_responses(function(req) httr2::response(503L))
  expect_error(suppressMessages(aec_download(27966, one)), class = "readaec_offline")
  httr2::local_mocked_responses(function(req) csv_reply(new_text))
  expect_identical(readLines(suppressMessages(aec_download(27966, one))), new_text)
})

test_that("requests give up on a server that stalls, and do not wait an hour", {
  req <- aec_request("https://results.aec.gov.au/x.csv")
  expect_identical(req$options$connecttimeout, 20L)
  expect_identical(req$options$low_speed_limit, 1L)
  expect_identical(req$options$low_speed_time, 60L)
  busy <- req$policies$retry_is_transient
  expect_true(busy(httr2::response(503L)))
  expect_true(busy(httr2::response(429L, headers = "Retry-After: 5")))
  expect_false(busy(httr2::response(429L, headers = "Retry-After: 3600")))
  expect_false(busy(httr2::response(404L)))
})

test_that("refresh must be TRUE or FALSE", {
  local_empty_cache()
  expect_error(aec_download(27966, one, refresh = "yes"), "refresh", class = "readaec_input_error")
  expect_error(aec_download(27966, one, refresh = NA), "refresh", class = "readaec_input_error")
})
