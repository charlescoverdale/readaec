test_that("the lists of events are complete and in order", {
  e <- list_elections()
  expect_identical(e$year, c(2001, 2004, 2007, 2010, 2013, 2016, 2019, 2022, 2025))
  expect_identical(e$year, as.numeric(format(e$date, "%Y")))
  # Every general election day has been a Saturday
  expect_true(all(format(e$date, "%u") == "6"))
  expect_identical(e$year[!e$has_downloads], 2001)
  expect_identical(e$year[e$type == "double_dissolution"], 2016)

  b <- list_by_elections()
  expect_identical(nrow(b), 25L)
  expect_false(anyDuplicated(b$event_id) > 0)
  expect_false(is.unsorted(rev(b$date)))
  expect_true(all(format(b$date, "%u") == "6"))
  expect_true(all(b$state %in% AEC_STATES))
  expect_identical(b$division[!b$has_downloads], "Werriwa")

  expect_identical(list_referendums()$date, as.Date("2023-10-14"))
})

test_that("a year that will not do is refused before anything is downloaded", {
  local_aec_files()
  not_a_year <- list("2022", NA, NA_real_, NULL, c(2019, 2022), numeric(), TRUE)
  for (f in list(get_fp, get_tpp, get_tcp, get_dop, get_fp_by_booth, get_tcp_by_booth,
                 get_tpp_by_booth, get_members_elected, get_senate, get_senators_elected,
                 get_candidates, get_polling_places, get_enrolment, get_turnout)) {
    for (y in not_a_year) expect_error(f(y), "one election year", class = "readaec_input_error")
    expect_error(f(2021), "not a federal election year", class = "readaec_input_error")
    expect_error(f(2001), "files start in 2004", class = "readaec_input_error")
  }
})

test_that("2014 is an election for the Senate in Western Australia alone", {
  local_aec_files()
  s <- get_senators_elected(2014)
  expect_identical(unique(s$state), "WA")
  expect_identical(nrow(s), 6L)
  expect_error(get_fp(2014), "not a federal election year")
  expect_error(get_candidates(2014), "not a federal election year")
})
