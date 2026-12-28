# Getting files: what is asked for, what is kept, and what is said when it fails.

one <- "HouseTurnoutByDivisionDownload-27966"
old_text <- c("meta", "DivisionID,DivisionNm", "1,Old")
new_text <- c("meta", "DivisionID,DivisionNm", "2,New")
reply <- function(...) httr2::response(200L, body = charToRaw(paste0(c(...), "\n", collapse = "")))

# A saved copy of the file, `days` old
save_copy <- function(dir, text, days) {
  f <- file.path(dir, paste0(one, ".csv"))
  writeLines(text, f)
  Sys.setFileTime(f, Sys.time() - days * 24 * 3600)
  f
}

test_that("a file is downloaded once, and again when asked", {
  dir <- local_empty_cache()
  asked <- character()
  httr2::local_mocked_responses(function(req) {
    asked <<- c(asked, req$url)
    reply(new_text)
  })
  path <- suppressMessages(aec_download(27966, one))
  expect_identical(asked, paste0("https://results.aec.gov.au/27966/Website/Downloads/", one, ".csv"))
  expect_identical(readLines(path), new_text)
  expect_identical(list.files(dir), paste0(one, ".csv"))
  aec_download(27966, one)
  expect_length(asked, 1L)
  suppressMessages(aec_download(27966, one, refresh = TRUE))
  expect_length(asked, 2L)
  expect_error(aec_download(27966, one, refresh = NA), "refresh", class = "readaec_input_error")

  # The 2004 files are in a folder of their own
  suppressMessages(aec_download(12246, "HouseTppByDivisionDownload-12246"))
  expect_identical(
    asked[3], "https://results.aec.gov.au/12246/results/Downloads/HouseTppByDivisionDownload-12246.csv"
  )
  # The address can be changed to a copy of the AEC's site
  options(readaec.base_url = "https://example.org/copy/")
  suppressMessages(aec_download(27966, one, refresh = TRUE))
  expect_identical(asked[4], paste0("https://example.org/copy/27966/Website/Downloads/", one, ".csv"))
})

test_that("a saved copy is used for as long as readaec.cache_ttl says", {
  f <- save_copy(local_empty_cache(), old_text, days = 29)
  httr2::local_mocked_responses(function(req) reply(new_text))
  expect_identical(readLines(aec_download(27966, one)), old_text)
  options(readaec.cache_ttl = 24)
  expect_identical(readLines(suppressMessages(aec_download(27966, one))), new_text)
})

test_that("options that make no sense are refused", {
  local_empty_cache()
  for (bad in list(-1, "a day", NA_real_, c(1, 2))) {
    options(readaec.cache_ttl = bad)
    expect_error(aec_cache_ttl(), "cache_ttl", class = "readaec_input_error")
  }
  options(readaec.base_url = "example.org")
  expect_error(aec_base_url(), "base_url", class = "readaec_input_error")
  options(readaec.cache_dir = c("a", "b"))
  expect_error(aec_cache_dir(), "cache_dir", class = "readaec_input_error")
})

# Since 24 December 2026 the AEC has sent its home page in place of every
# results file, with status 200.
home_page <- c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("<!DOCTYPE html>\n<html>\n<title>AEC</title>\n"))

failures <- list(
  "a web page" = list(function(req) httr2::response(200L, body = home_page), "web page"),
  "no file" = list(function(req) httr2::response(404L), "no such file"),
  "a refusal" = list(function(req) httr2::response(403L), "refused"),
  "a broken server" = list(function(req) httr2::response(500L), "HTTP 500"),
  "an empty reply" = list(function(req) httr2::response(200L), "empty reply"),
  "half a file" = list(
    function(req) httr2::response(200L, body = charToRaw(paste(c(new_text, "3,Ne"), collapse = "\n"))), "cut short"
  ),
  "column names and no rows" = list(function(req) reply(new_text[1:2]), "no rows"),
  "some other text" = list(function(req) reply("{\"error\": 5}", "{sorry}"), "not one of the AEC's tables"),
  "a lost connection" = list(
    function(req) rlang::abort("Timeout was reached", class = "httr2_failure"), "Timeout was reached"
  )
)

for (what in names(failures)) local({
  says <- failures[[what]][[2]]
  answer <- failures[[what]][[1]]
  class <- if (what == "no file") "readaec_missing" else "readaec_offline"

  test_that(paste(what, "is an error, and what is saved is left as it was"), {
    dir <- local_empty_cache()
    httr2::local_mocked_responses(answer)
    e <- expect_error(suppressMessages(aec_download(27966, one)), says, class = class)
    expect_match(conditionMessage(e), paste0("results.aec.gov.au/27966/Website/Downloads/", one))
    expect_length(list.files(dir), 0L)

    # With an old copy, the copy is used and its date given
    f <- save_copy(dir, old_text, days = 40)
    day <- format(Sys.time() - 40 * 24 * 3600, "%Y-%m-%d")
    expect_warning(path <- suppressMessages(aec_download(27966, one)), day, class = "readaec_old_copy")
    expect_identical(readLines(path), old_text)
    # It is not passed off as new to someone who asked for a new one
    expect_error(suppressMessages(aec_download(27966, one, refresh = TRUE)), day, class = class)
    expect_identical(readLines(f), old_text)
  })
})

test_that("the error says how to read the Internet Archive's copies", {
  local_empty_cache()
  httr2::local_mocked_responses(failures[["a web page"]][[1]])
  expect_error(suppressMessages(get_tpp(2022)), "readaec.base_url = \"https://web.archive.org/web/2026id_/https://results.aec.gov.au\"", fixed = TRUE)
})

test_that("a web page saved by version 0.2.1 is not used", {
  dir <- local_empty_cache()
  writeBin(home_page, file.path(dir, paste0(one, ".csv")))
  httr2::local_mocked_responses(function(req) reply(new_text))
  expect_identical(readLines(suppressMessages(aec_download(27966, one))), new_text)
})

test_that("requests give up on a server that stalls, and do not wait an hour", {
  req <- aec_request("https://results.aec.gov.au/x.csv")
  expect_identical(req$options$connecttimeout, 20L)
  expect_identical(req$options$low_speed_time, 60L)
  busy <- req$policies$retry_is_transient
  expect_true(busy(httr2::response(503L)))
  expect_false(busy(httr2::response(429L, headers = "Retry-After: 3600")))
  expect_false(busy(httr2::response(404L)))
})

test_that("clear_cache() leaves the user's own files alone", {
  dir <- local_empty_cache()
  dir.create(file.path(dir, "results"))
  saved <- c("HouseTppByDivisionDownload-31496.csv",
             "HouseStateFirstPrefsByPollingPlaceDownload-31496-NSW.csv")
  own <- c("thesis.docx", "results_2022.csv", "HouseTpp.csv", "results/model.csv")
  file.create(file.path(dir, c(saved, own)))
  expect_message(expect_message(clear_cache(), "Deleted 2"), "Left 4")
  expect_setequal(list.files(dir, recursive = TRUE), own)
})

test_that("clear_cache() empties the package's own folder", {
  home <- tempfile("home-")
  old_env <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  op <- options(readaec.cache_dir = NULL)
  on.exit({
    options(op)
    if (is.na(old_env)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old_env)
    unlink(home, recursive = TRUE)
  })
  file.create(file.path(aec_cache_dir(), "file_from_an_old_version.rds"))
  suppressMessages(clear_cache())
  expect_length(list.files(home, recursive = TRUE), 0L)
})
