# Does every function that downloads still work? Run once a week, and by hand:
#
#   LIVE_CHECKS=true Rscript -e 'testthat::test_local(".", filter = "live")'
#
# A failure means that the AEC's results site is offline or has changed. To run
# the checks against the Internet Archive's copy instead, set
# READAEC_BASE_URL=https://web.archive.org/web/2026id_/https://results.aec.gov.au
#
# The AEC refuses requests from some networks (HTTP 403), GitHub's among them.
# That says nothing about the files, so those checks are skipped, not failed.

live <- function(expr) {
  old <- options(
    readaec.cache_dir = file.path(tempdir(), "readaec-live"),
    readaec.base_url = Sys.getenv("READAEC_BASE_URL", AEC_SITE)
  )
  on.exit(options(old))
  tryCatch(suppressMessages(expr), readaec_offline = function(e) {
    if (grepl("HTTP 403", conditionMessage(e))) skip("The AEC refuses requests from this network.")
    stop(e)
  })
}

test_that("the 2025 result by division is the one declared", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  tpp <- live(get_tpp(2025))
  expect_identical(c(sum(tpp$alp_votes), sum(tpp$total_votes)), c(8553231, 15490236))
  fp <- live(get_fp(2025))
  expect_identical(sum(fp$total_votes[fp$formal]), 15490236)
  tcp <- live(get_tcp(2025))
  expect_identical(sum(tcp$total_votes), 15490236)
  turnout <- live(get_turnout(2025))
  expect_identical(sum(turnout$turnout), sum(fp$total_votes))
})

test_that("members, candidates and swings are there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  expect_identical(sum(live(get_members_elected(2025))$partyab == "ALP"), 94L)
  expect_identical(sum(live(get_candidates(2025))$elected == "Y"), 150L)
  expect_identical(sum(live(get_swing(2022, 2025))$seat_changed, na.rm = TRUE), 20L)
})

test_that("polling places add up to the ordinary votes of the divisions", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  fp <- live(get_fp(2025))
  nt <- live(get_fp_by_booth(2025, state = "NT"))
  expect_identical(sum(nt$ordinaryvotes), sum(fp$ordinaryvotes[fp$state == "NT"]))
  tcp <- live(get_tcp_by_booth(2025))
  expect_identical(sum(tcp$ordinaryvotes), sum(fp$ordinaryvotes[fp$formal]))
  tpp <- live(get_tpp_by_booth(2025))
  expect_identical(sum(tpp$total_votes), sum(fp$ordinaryvotes[fp$formal]))
  places <- live(get_polling_places(2025))
  expect_true(all(tpp$pollingplaceid %in% places$pollingplaceid))
})

test_that("the latest election is in the list", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  # There has to be one about every three years and four months at the latest
  expect_lt(as.numeric(Sys.Date() - max(list_elections()$date)), 3.5 * 365)
})
