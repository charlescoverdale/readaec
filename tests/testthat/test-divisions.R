# Results by division. Values are the AEC's published figures.

test_that("a year that will not do is refused by every function", {
  local_aec_files()
  downloads <- list(get_fp, get_tcp, get_tpp, get_members_elected, get_candidates, get_turnout,
                    get_fp_by_booth, get_tcp_by_booth, get_tpp_by_booth, get_polling_places)
  for (f in downloads) {
    for (y in list("2022", NA, NULL, c(2019, 2022), numeric(), TRUE)) {
      expect_error(f(y), "`year` must be one election year", class = "readaec_input_error")
    }
    for (y in c(2021, 2022.5, Inf)) expect_error(f(y), "is not", class = "readaec_input_error")
    expect_error(f(2001), "start in 2004", class = "readaec_input_error")
    expect_error(f(2022, refresh = "yes"), "refresh", class = "readaec_input_error")
  }
})

test_that("the list of elections is in order, and every polling day a Saturday", {
  e <- list_elections()
  expect_identical(e$year, as.numeric(format(e$date, "%Y")))
  expect_false(is.unsorted(e$date, strictly = TRUE))
  expect_true(all(format(e$date, "%u") == "6"))
  expect_identical(e$year[!e$has_downloads], 2001)
})

test_that("two-party votes add to the national result at every election", {
  local_aec_files()
  # 2004 to 2022: www.aec.gov.au/Elections/federal_elections/tpp-results.htm
  # 2025: results.aec.gov.au/31496/Website/HouseTppByState-31496.htm
  # The swings are the change between them
  share <- c(`2004` = 47.26, `2007` = 52.70, `2010` = 50.12, `2013` = 46.51,
             `2016` = 49.64, `2019` = 48.47, `2022` = 52.13, `2025` = 55.22)
  columns <- names(get_tpp(2004))
  for (i in seq_along(share)) {
    t <- get_tpp(as.numeric(names(share)[i]))
    expect_identical(names(t), columns)
    expect_identical(round(100 * sum(t$alp_votes) / sum(t$total_votes), 2), share[[i]])
    expect_identical(t$alp_votes + t$lnp_votes, t$total_votes)
    if (i > 1) {
      swing <- weighted.mean(t$alp_swing, t$total_votes, na.rm = TRUE)
      expect_lt(abs(swing - (share[[i]] - share[[i - 1]])), 0.25)
    }
  }
})

test_that("Kooyong in 2022 agrees across first preferences, the final count and turnout", {
  local_aec_files()
  k <- subset(get_fp(2022), division == "Kooyong")
  expect_identical(k$total_votes[k$surname == "RYAN"], 41303)
  expect_identical(k$swing[k$surname == "FRYDENBERG"], -6.51)
  expect_identical(k$total_votes[!k$formal], 3046)
  types <- c("ordinaryvotes", "absentvotes", "provisionalvotes", "prepollvotes", "postalvotes")
  expect_identical(rowSums(k[types]), k$total_votes)

  final <- get_tcp(2022)
  expect_identical(final$surname, c("RYAN", "FRYDENBERG"))
  expect_identical(final$total_votes, c(54276, 48241))
  expect_identical(sum(k$total_votes[k$formal]), sum(final$total_votes))

  t <- subset(get_turnout(2022), division == "Kooyong")
  expect_identical(c(t$enrolment, t$turnout), c(112972, 105563))
  expect_identical(sum(k$total_votes), t$turnout)
})

test_that("the 2004 files read like the rest", {
  local_aec_files()
  old <- get_fp(2004)
  new <- get_fp(2025)
  expect_identical(vapply(old, class, ""), vapply(new, class, ""))
  # The AEC's mark for "sitting member" is on the candidate who won
  k <- subset(old, division == "Kooyong")
  expect_identical(k$surname[k$elected == "Y"], "GEORGIOU")
  expect_true(all(is.na(k$historicelected)))
  expect_named(get_candidates(2004), names(get_candidates(2022)))
})

test_that("members elected are the AEC's, under the old column name too", {
  local_aec_files()
  seats <- c(`2004` = 60, `2007` = 83, `2010` = 72, `2013` = 55, `2016` = 69, `2019` = 68, `2022` = 77, `2025` = 94)
  for (y in names(seats)) {
    m <- get_members_elected(as.numeric(y))
    expect_identical(sum(m$party == "ALP"), as.integer(seats[[y]]))
    expect_identical(m$partyab, m$party)
  }
  # The AEC's file for 2010 has LNQ for the 21 members of Queensland's merged party
  expect_identical(sum(get_members_elected(2010)$party == "LNP"), 21L)
  # One Nation is HAN in the files for 2004
  one <- get_fp(2004)
  expect_true(all(one$party[grepl("One Nation", one$party_name)] == "ON"))
})

test_that("candidates for both chambers", {
  local_aec_files()
  h <- get_candidates(2022)
  expect_identical(h$party[h$surname == "MITCHEM"], "GRN")
  s <- get_candidates(2022, chamber = "Senate")
  expect_identical(s$surname[s$elected == "Y"], c("GALLAGHER", "POCOCK"))
  for (bad in list("lords", 1, NA, NULL, c("house", "senate"))) {
    expect_error(get_candidates(2022, chamber = bad), "chamber", class = "readaec_input_error")
  }
  # Western Australia's 2013 result did not stand. Dropulich won a seat in it
  expect_message(void <- get_candidates(2013, "senate"), "year = 2014")
  expect_true("DROPULICH" %in% void$surname[void$elected == "Y"])
  again <- get_candidates(2014, "senate")
  expect_setequal(again$surname[again$elected == "Y"],
                  c("JOHNSTON", "BULLOCK", "LUDLAM", "CASH", "WANG", "REYNOLDS"))
  expect_error(get_candidates(2014), "is not", class = "readaec_input_error")
})
