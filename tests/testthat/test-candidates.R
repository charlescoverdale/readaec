test_that("candidates for both chambers", {
  local_aec_files()
  h <- get_candidates(2022)
  expect_identical(sum(h$division == "Kooyong"), 11L)
  expect_identical(h$party[h$surname == "MITCHEM"], "GRN")
  s <- get_candidates(2022, chamber = "Senate")
  expect_false("division" %in% names(s))
  expect_identical(s$surname[s$elected == "Y"], c("GALLAGHER", "POCOCK"))
  for (bad in list("lords", 1, NA, NULL, c("house", "senate"))) {
    expect_error(get_candidates(2022, chamber = bad), "chamber", class = "readaec_input_error")
  }
})

test_that("polling places at 0, 0 have no coordinates", {
  local_aec_files()
  p <- get_polling_places(2022)
  expect_false(any(p$latitude %in% 0))
  nowhere <- subset(p, pollingplace %in% c("Darlinghurst South", "Surry Hills") & division == "Sydney")
  expect_identical(nowhere$latitude, c(NA_real_, NA_real_))
  k <- subset(p, division == "Kooyong" & pollingplacetypeid == 1)
  expect_true(all(k$latitude > -38 & k$latitude < -37.7))
})

test_that("the 2004 list of places has the same columns, with no coordinates", {
  local_aec_files()
  old <- get_polling_places(2004)
  expect_identical(names(old), names(get_polling_places(2022)))
  expect_true(all(is.na(old$latitude)))
})

test_that("polling places can be kept for some divisions", {
  local_aec_files()
  a <- get_polling_places(2022, division = " kooyong ")
  expect_identical(unique(a$division), "Kooyong")
  b <- get_polling_places(2022, division = c("Kooyong", "Sydney"))
  expect_setequal(unique(b$division), c("Kooyong", "Sydney"))
  # One name that is wrong is said to be, and the other still works
  expect_warning(c <- get_polling_places(2022, division = c("Kooyong", "Kuyong")), "Kuyong")
  expect_identical(c, a)
  expect_error(get_polling_places(2022, division = 221), class = "readaec_input_error")
})

test_that("enrolment and turnout agree with the count", {
  local_aec_files()
  e <- subset(get_enrolment(2022), division == "Kooyong")
  t <- subset(get_turnout(2022), division == "Kooyong")
  expect_identical(e$enrolment, 112972)
  expect_identical(t$enrolment, e$enrolment)
  expect_identical(t$turnout, 105563)
  k <- subset(get_fp(2022), division == "Kooyong")
  expect_identical(sum(k$total_votes), t$turnout)
})
