# The AEC's files as they are now. Values are from the AEC's published results.
#
# These need the AEC's results site. When it is offline, set
# READAEC_TEST_BASE_URL to a copy, such as
# https://web.archive.org/web/2026id_/https://results.aec.gov.au

local_live <- function(env = parent.frame()) {
  skip_on_cran()
  base <- Sys.getenv("READAEC_TEST_BASE_URL", unset = "https://results.aec.gov.au")
  skip_if_offline(sub("^https?://([^/]+).*$", "\\1", base))
  local_empty_cache(env)
  local_options_free(list(readaec.base_url = base), env)
}

# The AEC's site being down is not a fault in the package. Anything else is.
live <- function(expr) {
  tryCatch(
    suppressMessages(expr),
    readaec_offline = function(e) skip(paste("Not reachable:", conditionMessage(e)))
  )
}

test_that("the 2025 House result can be downloaded", {
  local_live()
  t <- live(get_tpp(2025))
  expect_identical(c(sum(t$alp_votes), sum(t$total_votes)), c(8553231, 15490236))
  m <- live(get_members_elected(2025))
  expect_identical(sum(m$party == "ALP"), 94L)
})

test_that("the 2004 House result can be downloaded", {
  local_live()
  t <- live(get_tpp(2004))
  expect_identical(round(100 * sum(t$alp_votes) / sum(t$total_votes), 2), 47.26)
})

test_that("the 2025 Senate result can be downloaded", {
  local_live()
  s <- live(get_senators_elected(2025))
  expect_identical(nrow(s), 40L)
})

test_that("polling places can be downloaded for one state", {
  local_live()
  b <- live(get_fp_by_booth(2025, state = "NT"))
  expect_identical(unique(b$state), "NT")
  expect_setequal(unique(b$division), c("Lingiari", "Solomon"))
})

test_that("a by-election and the referendum can be downloaded", {
  local_live()
  t <- live(get_by_election_tcp("Dunkley"))
  expect_identical(sum(t$ordinaryvotes[t$surname == "BELYEA"]), 39033)
  r <- live(get_referendum_turnout(2023, by = "state"))
  expect_identical(sum(r$turnout), 15895231)
})
