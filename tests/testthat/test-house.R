# Values are from the AEC's published results.

test_that("two-party votes add to the national result at every election", {
  local_aec_files()
  # https://www.aec.gov.au/Elections/Australian_Electoral_History/House_of_Representative_1949_Present.htm
  share <- c(`2004` = 47.26, `2007` = 52.70, `2010` = 50.12, `2013` = 46.51,
             `2016` = 49.64, `2019` = 48.47, `2022` = 52.13)
  for (y in names(share)) {
    t <- get_tpp(as.numeric(y))
    expect_identical(round(100 * sum(t$alp_votes) / sum(t$total_votes), 2), share[[y]])
    expect_identical(t$alp_votes + t$lnp_votes, t$total_votes)
  }
  t <- get_tpp(2025)
  expect_identical(sum(t$alp_votes), 8553231)
  expect_identical(nrow(t), 150L)
})

test_that("two-party swings follow the nation, whoever was in government", {
  local_aec_files()
  # National swings to Labor from the same table
  national <- c(`2007` = 5.44, `2010` = -2.58, `2013` = -3.61, `2016` = 3.13,
                `2019` = -1.17, `2022` = 3.66)
  for (y in names(national)) {
    t <- get_tpp(as.numeric(y))
    average <- weighted.mean(t$alp_swing, t$total_votes, na.rm = TRUE)
    expect_lt(abs(average - national[[y]]), 0.15)
  }
})

test_that("every election's two-party table has the same columns", {
  local_aec_files()
  same <- c("division", "division_id", "state", "party", "alp_votes", "alp_pct",
            "lnp_votes", "lnp_pct", "total_votes", "alp_swing", "year")
  tables <- lapply(aec_elections$year[-1], get_tpp)
  for (t in tables) expect_identical(names(t), same)
  expect_identical(nrow(do.call(rbind, tables)), as.integer(150 * 6 + 151 * 2))
})

test_that("first preferences are the AEC's, with informal votes marked", {
  local_aec_files()
  k <- subset(get_fp(2022), division == "Kooyong")
  expect_identical(k$total_votes[k$surname == "RYAN"], 41303)
  expect_identical(k$swing[k$surname == "FRYDENBERG"], -6.51)
  expect_identical(k$total_votes[!k$formal], 3046)
  expect_identical(sum(!k$formal), 1L)
  # Formal votes are what the two-party count adds up to
  tpp <- subset(get_tpp(2022), division == "Kooyong")
  expect_identical(sum(k$total_votes[k$formal]), tpp$total_votes)
  types <- c("ordinaryvotes", "absentvotes", "provisionalvotes", "prepollvotes", "postalvotes")
  expect_identical(rowSums(k[types]), k$total_votes)
})

test_that("the 2004 files read like the rest", {
  local_aec_files()
  old <- get_fp(2004)
  new <- get_fp(2025)
  expect_identical(names(old), names(new))
  expect_identical(vapply(old, class, ""), vapply(new, class, ""))
  k <- subset(old, division == "Kooyong")
  # The AEC's mark for "sitting member" is on the candidate who won
  expect_identical(k$surname[k$elected == "Y"], "GEORGIOU")
  expect_true(all(is.na(k$historicelected)))
  expect_identical(
    subset(get_candidates(2004), division == "Kooyong" & elected == "Y")$surname, "GEORGIOU"
  )
})

test_that("the two-candidate count decides the seat", {
  local_aec_files()
  t <- get_tcp(2022)
  expect_identical(t$surname, c("RYAN", "FRYDENBERG"))
  expect_identical(t$total_votes, c(54276, 48241))
  m <- get_members_elected(2022)
  expect_identical(m$surname[m$division == "Kooyong"], "RYAN")
  expect_identical(nrow(m), 151L)
  expect_identical(sum(m$party == "ALP"), 77L)
})

test_that("the distribution of preferences goes from first preferences to the last two", {
  local_aec_files()
  d <- get_dop(2022)
  held <- subset(d, calculationtype == "Preference Count")
  first <- subset(held, countnumber == 0)
  fp <- subset(get_fp(2022), division == "Kooyong" & formal)
  expect_identical(first$calculationvalue[match(fp$surname, first$surname)], fp$total_votes)
  last <- subset(held, countnumber == max(countnumber) & calculationvalue > 0)
  expect_identical(last$calculationvalue, c(54276, 48241))
  # No votes are gained or lost on the way
  expect_length(unique(tapply(held$calculationvalue, held$countnumber, sum)), 1L)
  expect_identical(d$party[d$surname == "NEHMER"][1], "AJP")
  # This file calls the Greens in Victoria GVIC
  expect_true("GRN" %in% d$party)
  expect_false("GVIC" %in% d$party)
})

test_that("polling place files hold ordinary votes only", {
  local_aec_files()
  t <- get_tcp_by_booth(2022)
  whole <- get_tcp(2022)
  expect_identical(sum(t$ordinaryvotes[t$surname == "RYAN"]),
                   whole$ordinaryvotes[whole$surname == "RYAN"])
  expect_lt(sum(t$ordinaryvotes), sum(whole$total_votes))
})

test_that("booths are read for the states asked for, however written", {
  local_aec_files()
  two <- get_fp_by_booth(2022, state = c("nt", " ACT "))
  expect_identical(unique(two$state), c("NT", "ACT"))
  expect_identical(sum(!two$formal), length(unique(two$pollingplaceid)))
  expect_identical(get_fp_by_booth(2022, state = c("NT", "NT")), get_fp_by_booth(2022, state = "NT"))
  expect_error(get_fp_by_booth(2022, state = "Victoria"), "Victoria", class = "readaec_input_error")
  expect_error(get_fp_by_booth(2022, state = character()), "empty", class = "readaec_input_error")
  expect_error(get_fp_by_booth(2022, state = NA), class = "readaec_input_error")
})

test_that("booths with no votes or no earlier result have no share or swing", {
  local_aec_files()
  b <- get_tpp_by_booth(2022)
  expect_identical(sum(b$total_votes == 0), 28L)
  expect_true(all(is.na(b$alp_pct[b$total_votes == 0])))
  expect_true(all(is.na(b$alp_swing[b$total_votes == 0])))
  new <- subset(b, pollingplace == "EAV COVID19 Bean PPVC")
  expect_identical(new$alp_pct, 66.93)
  expect_identical(new$alp_swing, NA_real_)
  old <- subset(b, division == "Bean" & total_votes > 0)
  expect_identical(sum(is.na(old$alp_swing)), 1L)
})
