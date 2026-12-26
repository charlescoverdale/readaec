test_that("Senate rows add to the formal vote", {
  local_aec_files()
  s <- get_senate(2022)
  expect_identical(sum(s$total_votes), 285217)
  votes <- tapply(s$total_votes, s$group, sum)
  pocock <- s$group[grepl("POCOCK", s$candidatedetails)]
  expect_identical(votes[[pocock]], 60406)
  expect_identical(max(votes), 95184)
})

test_that("the group column has one name, and a candidate called Informal stays", {
  local_aec_files()
  a <- get_senate(2019)
  b <- get_senate(2022)
  expect_identical(names(a), names(b))
  expect_true("group" %in% names(a))
  expect_identical(a$total_votes[grepl("INFORMAL, Alfred", a$candidatedetails)], 477)
})

test_that("senators are listed in the order they were elected", {
  local_aec_files()
  s <- get_senators_elected(2022)
  expect_identical(nrow(s), 40L)
  expect_identical(s$surname[s$state == "ACT"], c("GALLAGHER", "POCOCK"))
  for (x in split(s$elected_order, s$state)) expect_identical(x, as.numeric(seq_along(x)))
})

test_that("the void 2013 result for Western Australia is pointed out", {
  local_aec_files()
  expect_message(old <- get_senators_elected(2013), "void")
  expect_message(get_senate(2013), "year = 2014")
  new <- expect_no_message(get_senators_elected(2014))
  # Dropulich took a seat in the count that did not stand
  expect_true("DROPULICH" %in% old$surname)
  expect_false("DROPULICH" %in% new$surname)
  expect_identical(new$surname, c("JOHNSTON", "BULLOCK", "LUDLAM", "CASH", "WANG", "REYNOLDS"))
})
