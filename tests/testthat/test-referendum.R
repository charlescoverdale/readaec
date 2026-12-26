test_that("the official result adds up and gives the known shares", {
  r <- get_referendum_result(2023)
  states <- r[r$state != "National", ]
  nation <- r[r$state == "National", ]
  for (col in c("yes_votes", "no_votes", "informal_votes", "total_votes")) {
    expect_identical(sum(states[[col]]), nation[[col]])
  }
  expect_identical(nation$yes_votes, 6286894)
  expect_identical(c(nation$yes_pct, nation$no_pct), c(39.94, 60.06))
  # Only the Australian Capital Territory voted Yes
  expect_identical(states$state[states$yes_pct > 50], "ACT")
})

test_that("the official result agrees with the AEC's turnout file", {
  local_aec_files()
  t <- get_referendum_turnout(2023, by = "state")
  r <- get_referendum_result(2023)
  expect_identical(t$turnout, r$total_votes[match(t$state, r$state)])
  expect_identical(sum(t$enrolment), 17671784)
  d <- get_referendum_turnout(2023)
  expect_true(all(c("division", "division_id", "enrolment", "turnout") %in% names(d)))
  expect_error(get_referendum_turnout(2023, by = "booth"), "by", class = "readaec_input_error")
})

test_that("polling place files hold part of the vote", {
  local_aec_files()
  b <- get_referendum_by_booth(2023, state = "TAS")
  expect_identical(sum(b$yesvotes), 124444)
  expect_identical(sum(b$novotes), 176761)
  expect_identical(b$yesvotes + b$novotes, b$formalvotes)
  expect_true(all(c("division", "division_id", "pollingplace") %in% names(b)))
  r <- get_referendum_result(2023)
  expect_lt(sum(b$yesvotes), r$yes_votes[r$state == "TAS"])
})

test_that("only years with a referendum will do", {
  for (bad in list(1999, "2023", NA, NULL, c(2023, 2023))) {
    expect_error(get_referendum_result(bad), "referendum year", class = "readaec_input_error")
    expect_error(get_referendum_by_booth(bad), "referendum year", class = "readaec_input_error")
    expect_error(get_referendum_turnout(bad), "referendum year", class = "readaec_input_error")
  }
})
