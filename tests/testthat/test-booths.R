# Results by polling place. Values are the AEC's published figures.

test_that("polling places hold the ordinary votes of the division", {
  local_aec_files()
  t <- get_tcp_by_booth(2022)
  whole <- get_tcp(2022)
  expect_identical(sum(t$ordinaryvotes[t$surname == "RYAN"]),
                   whole$ordinaryvotes[whole$surname == "RYAN"])
})

test_that("first preferences are read for the states asked for, however written", {
  local_aec_files()
  two <- get_fp_by_booth(2022, state = c("nt", " ACT ", "NT"))
  expect_identical(unique(two$state), c("NT", "ACT"))
  expect_identical(sum(!two$formal), length(unique(two$pollingplaceid)))
  expect_error(get_fp_by_booth(2022, state = c("ACT", "Victoria")), "Victoria", class = "readaec_input_error")
  for (bad in list(character(), NA, NA_character_, 3)) {
    expect_error(get_fp_by_booth(2022, state = bad), "`state` must be", class = "readaec_input_error")
  }
})

test_that("a state that cannot be downloaded is an error, not a table without it", {
  dir <- local_aec_files()
  file.remove(file.path(dir, "HouseStateFirstPrefsByPollingPlaceDownload-27966-ACT.csv"))
  httr2::local_mocked_responses(function(req) httr2::response(503L))
  expect_error(suppressMessages(get_fp_by_booth(2022, state = c("NT", "ACT"))), "27966-ACT",
               class = "readaec_offline")
})

test_that("places with no votes or no earlier result have no share or swing", {
  local_aec_files()
  b <- get_tpp_by_booth(2022)
  empty <- b$total_votes == 0
  expect_identical(sum(empty), 28L)
  expect_true(all(is.na(b$alp_pct[empty]) & is.na(b$alp_swing[empty])))
  new <- subset(b, pollingplace == "EAV COVID19 Bean PPVC")
  expect_identical(c(new$alp_pct, new$alp_swing), c(66.93, NA))
})

test_that("early voting centres in 2010 have no swing between the two sides", {
  dir <- local_aec_files()
  # In 2010 each division's own office was one of them, under this name
  rename <- function(x) sub("Richmond KOOYONG PPVC", "Divisional Office (PREPOLL)", x, fixed = TRUE)
  tpp <- rename(readLines(file.path(dir, "HouseTppByPollingPlaceDownload-27966.csv"), warn = FALSE))
  tcp <- rename(readLines(file.path(dir, "HouseTcpByCandidateByPollingPlaceDownload-27966.csv"), warn = FALSE))
  writeLines(tpp, file.path(dir, "HouseTppByPollingPlaceDownload-15508.csv"))
  writeLines(tcp, file.path(dir, "HouseTcpByCandidateByPollingPlaceDownload-15508.csv"))
  for (f in list(get_tpp_by_booth, get_tcp_by_booth)) {
    now <- f(2022)
    then <- f(2010)
    swing <- intersect(names(now), c("alp_swing", "swing"))
    early <- grepl("PPVC", now$pollingplace) | then$pollingplace == "Divisional Office (PREPOLL)"
    expect_true("Divisional Office (PREPOLL)" %in% then$pollingplace)
    expect_true(any(early) && any(!is.na(now[[swing]][early])))
    expect_true(all(is.na(then[[swing]][early])))
    expect_identical(then[[swing]][!early], now[[swing]][!early])
  }
})

test_that("places at 0, 0 have no coordinates, and 2004 has none at all", {
  local_aec_files()
  p <- get_polling_places(2022)
  expect_false(any(p$latitude %in% 0))
  nowhere <- subset(p, pollingplace %in% c("Darlinghurst South", "Surry Hills") & division == "Sydney")
  expect_identical(nowhere$latitude, c(NA_real_, NA_real_))
  k <- subset(p, division == "Kooyong" & pollingplacetypeid == 1)
  expect_true(all(k$latitude > -38 & k$latitude < -37.7))
  old <- get_polling_places(2004)
  expect_identical(vapply(old, class, ""), vapply(p, class, ""))
  expect_true(all(is.na(old$latitude)))
})

test_that("polling places can be kept for some divisions", {
  local_aec_files()
  expect_identical(unique(get_polling_places(2022, division = " kooyong ")$division), "Kooyong")
  expect_setequal(get_polling_places(2022, division = c("Kooyong", "Sydney"))$division, c("Kooyong", "Sydney"))
  expect_error(get_polling_places(2022, division = c("Kooyong", "Sidney")), "Did you mean \"Sydney\"",
               class = "readaec_input_error")
  expect_error(get_polling_places(2022, division = "Nowhere at all"), "get_tpp", class = "readaec_input_error")
  for (bad in list(221, NA_character_, character(), "")) {
    expect_error(get_polling_places(2022, division = bad), "`division` must be", class = "readaec_input_error")
  }
})
