test_that("a by-election is found by name, and by year where there were two", {
  expect_identical(by_election_lookup(" dunkley ")$event_id, 29778)
  expect_identical(by_election_lookup("Mayo", 2018)$event_id, 22695)
  expect_identical(by_election_lookup("Mayo", 2008)$event_id, 13826)
  expect_error(by_election_lookup("Mayo"), "2018 and 2008", class = "readaec_input_error")
  expect_error(by_election_lookup("Dunkley", 2019), "in 2024", class = "readaec_input_error")
  expect_error(by_election_lookup("Sydney"), "no by-election", class = "readaec_input_error")
  expect_error(by_election_lookup("Werriwa"), "no results files", class = "readaec_input_error")
  for (bad in list(c("Mayo", "Aston"), NA_character_, 210, NULL, character())) {
    expect_error(by_election_lookup(bad), "one division name", class = "readaec_input_error")
  }
  expect_error(by_election_lookup("Mayo", "2018"), "one year", class = "readaec_input_error")
})

test_that("the official results are whole and agree with themselves", {
  b <- subset(list_by_elections(), has_downloads)
  expect_identical(nrow(b), 24L)
  for (i in seq_len(nrow(b))) {
    r <- get_by_election_result(b$division[i], b$year[i])
    f <- r[r$formal, ]
    expect_identical(sum(!r$formal), 1L)
    expect_identical(sum(f$elected == "Y"), 1L)
    expect_identical(sum(!is.na(f$tcp_votes)), 2L)
    expect_identical(sum(f$tcp_votes, na.rm = TRUE), sum(f$total_votes))
    expect_identical(which.max(f$tcp_votes), which(f$elected == "Y"))
    expect_true(all(f$total_votes <= f$tcp_votes, na.rm = TRUE))
    expect_identical(unique(r$date), b$date[i])
  }
})

test_that("Dunkley and Farrer have the AEC's figures", {
  d <- get_by_election_result("Dunkley")
  expect_identical(d$tcp_votes[d$surname == "BELYEA"], 48019)
  expect_identical(d$tcp_votes[d$surname == "CONROY"], 43093)
  expect_identical(sum(d$total_votes[d$formal]), 91112)
  expect_identical(d$total_votes[!d$formal], 3930)
  f <- get_by_election_result("Farrer")
  expect_identical(f$tcp_votes[f$elected == "Y"], 58294)
  expect_identical(sum(f$total_votes), 108885)
})

test_that("polling place files hold the ordinary votes of the official result", {
  local_aec_files()
  official <- get_by_election_result("Dunkley")
  fp <- get_by_election_fp("Dunkley")
  booths <- tapply(fp$ordinaryvotes, fp$surname, sum)
  expect_equal(booths[official$surname], official$ordinaryvotes, ignore_attr = TRUE)
  tcp <- get_by_election_tcp("Dunkley")
  expect_identical(sum(tcp$ordinaryvotes[tcp$surname == "BELYEA"]), 39033)
  expect_identical(unique(tcp$date), as.Date("2024-03-02"))
})

test_that("by-election swings are to Labor", {
  local_aec_files()
  t <- get_by_election_tpp("Dunkley")
  # Labor went from 56.27% to 52.70%
  average <- weighted.mean(t$alp_swing, t$total_votes, na.rm = TRUE)
  expect_lt(abs(average - (52.70 - 56.27)), 0.5)
  expect_false("swing" %in% names(t))
})

test_that("by-election tables have the columns of the general election ones", {
  local_aec_files()
  swap <- function(x) c(setdiff(names(x), "date"), "year")
  expect_identical(swap(get_by_election_fp("Dunkley")), names(get_fp_by_booth(2022, "NT")))
  expect_identical(swap(get_by_election_tcp("Dunkley")), names(get_tcp_by_booth(2022)))
  expect_identical(swap(get_by_election_tpp("Dunkley")), names(get_tpp_by_booth(2022)))
  expect_identical(swap(get_by_election_candidates("Dunkley")), names(get_candidates(2022)))
  expect_identical(get_by_election_candidates("Dunkley")$party[4], "GRN")
})
