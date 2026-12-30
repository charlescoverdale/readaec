# Change between elections. The AEC's own files are the check.

swing <- function(...) as.data.frame(get_swing(...))

test_that("seats that changed hands are the AEC's own list at every election", {
  local_aec_files()
  years <- c(2004, 2007, 2010, 2013, 2016, 2019, 2022, 2025)
  many <- c(27, 18, 22, 19, 9, 20, 20)
  for (i in seq_along(many)) {
    s <- swing(years[i], years[i + 1])
    got <- s$division[s$seat_changed %in% TRUE]
    list <- aec_table(aec_event(years[i + 1]), "HouseSeatsWhichChangedHands", "division")$division
    expect_length(list, many[i])
    # Bob Katter's party changed and the AEC does not count it
    expect_setequal(got, c(list, if (years[i + 1] == 2013) "Kennedy"))
  }
})

test_that("every division at either election has one row", {
  local_aec_files()
  years <- aec_elections$year[-1]
  for (i in seq_along(years)[-1]) {
    s <- swing(years[i - 1], years[i])
    a <- get_tpp(years[i - 1])
    b <- get_tpp(years[i])
    expect_setequal(s$division_from[!is.na(s$division_from)], a$division)
    expect_false(anyDuplicated(s$division_from[!is.na(s$division_from)]) > 0)
    kept <- !is.na(s$alp_pct_to)
    expect_setequal(s$division[kept], b$division)
    expect_false(anyDuplicated(s$division[kept]) > 0)
    # The shares are those of the division named
    expect_identical(s$alp_pct_to[kept], b$alp_pct[match(s$division[kept], b$division)])
  }
})

test_that("a renamed division is one division", {
  local_aec_files()
  s <- swing(2016, 2019, division = "Cooper")
  expect_identical(s$division_from, "Batman")
  expect_identical(s, swing(2016, 2019, division = "batman"))
  expect_false(is.na(s$alp_swing))
  # The AEC kept the number here and gave a new one there
  expect_identical(swing(2013, 2016, division = "Fenner")$division_from, "Fraser")
  expect_identical(nrow(swing(2019, 2022, division = "Corangamite")), 1L)
  # Followed through more than one election
  expect_identical(swing(2013, 2025, division = "Cooper")$division_from, "Batman")
})

test_that("a name that moved to another division is not mixed up", {
  local_aec_files()
  reid <- swing(2007, 2010, division = "Reid")
  expect_identical(reid$division_from, c("Lowe", "Reid"))
  expect_identical(is.na(reid$alp_pct_to), c(FALSE, TRUE))
  # Lowe was 57.37 and the old Reid 66.80
  expect_identical(reid$alp_pct_from[2], 66.80)
  hunter <- swing(2013, 2016, division = "Hunter")
  expect_identical(hunter$division_from, c("Charlton", "Hunter"))
  # The Fraser of 2019 is in Melbourne and has nothing to do with Canberra's
  expect_identical(swing(2013, 2019, division = "Fenner")$division_from, "Fraser")
  fraser <- swing(2016, 2019, division = "Fraser")
  expect_identical(fraser$state, "VIC")
  expect_true(is.na(fraser$division_from))
})

test_that("redrawn boundaries are flagged and the AEC's swing given beside", {
  local_aec_files()
  s <- swing(2022, 2025)
  r <- s[s$division == "Riverina", ]
  expect_identical(r$alp_swing, 2.23)
  expect_identical(r$aec_alp_swing, -2.91)
  expect_true(r$redistribution_flag)
  # Only New South Wales, Victoria, Western Australia and the Northern
  # Territory were redrawn between these elections
  drawn <- c("NSW", "VIC", "WA", "NT")
  expect_setequal(unique(s$state[s$redistribution_flag %in% TRUE]), drawn)
  # Not known where the AEC gives no swing
  expect_true(is.na(s$redistribution_flag[s$division == "Brisbane"]))
  # New and abolished divisions
  expect_true(all(s$redistribution_flag[is.na(s$division_from) | is.na(s$alp_pct_to)]))
})

test_that("the flag looks at every election in between", {
  local_aec_files()
  a <- swing(2019, 2022, division = "Riverina")
  b <- swing(2019, 2025, division = "Riverina")
  expect_false(a$redistribution_flag)
  expect_true(b$redistribution_flag)
  # There is no AEC swing over two elections
  expect_true(is.na(b$aec_alp_swing))
})

test_that("winners are the members elected, not the two-party leader", {
  local_aec_files()
  k <- swing(2019, 2022, division = "Kooyong")
  expect_identical(c(k$winner_from, k$winner_to), c("LP", "IND"))
  expect_identical(k$tpp_leader_to, "LNP")
  expect_true(k$seat_changed)
  expect_identical(k$alp_swing, -k$lnp_swing)
  # Queensland's merged party had three codes over these elections
  q <- swing(2007, 2010, state = "QLD")
  d <- q[q$division == "Maranoa", ]
  expect_identical(c(d$winner_from, d$winner_to), c("NP", "LNP"))
  expect_false(d$seat_changed)
})

test_that("rows can be kept by state and by division", {
  local_aec_files()
  two <- swing(2019, 2022, state = c("vic", "TAS"))
  expect_setequal(unique(two$state), c("VIC", "TAS"))
  expect_identical(nrow(two), 44L)
  pair <- swing(2019, 2022, division = c("Kooyong", "Curtin"))
  expect_setequal(pair$division, c("Kooyong", "Curtin"))
  expect_error(swing(2019, 2022, division = "Nowhere"), "Nowhere", class = "readaec_input_error")
  expect_error(swing(2019, 2022, division = 210), "`division` must be", class = "readaec_input_error")
  expect_error(swing(2019, 2022, state = "Victoria"), "Victoria", class = "readaec_input_error")
  expect_error(swing(2019, 2022, division = "Kooyong", state = "WA"), "None of the divisions",
               class = "readaec_input_error")
})

test_that("the two years must be in order", {
  local_aec_files()
  expect_error(get_swing(2022, 2019), "earlier", class = "readaec_input_error")
  expect_error(get_swing(2022, 2022), "earlier", class = "readaec_input_error")
  expect_error(get_swing(2022, c(2022, 2025)), "`to` must be", class = "readaec_input_error")
  expect_error(get_swing("2022", 2025), "`from` must be", class = "readaec_input_error")
})
