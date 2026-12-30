# Turning a file into a table.

csv <- function(..., env = parent.frame()) {
  f <- tempfile(fileext = ".csv")
  writeLines(c(...), f, useBytes = TRUE)
  do.call(on.exit, list(bquote(unlink(.(f))), add = TRUE), envir = env)
  f
}

test_that("codes stay text, counts become numbers and accents survive", {
  x <- aec_read(
    csv("2025 Federal Election", "StateAb,GivenNm,Surname,PremisesPostCode,OrdinaryVotes,Swing",
        "NT,F,NU\u00d1EZ,0800,12,-1.5", "NT,NA,O'DWYER,0801,,"),
    c("state", "given_name", "surname", "premisespostcode", "ordinaryvotes", "swing")
  )
  expect_identical(x$given_name, c("F", "NA"))
  expect_identical(x$surname, c("NU\u00d1EZ", "O'DWYER"))
  expect_identical(x$premisespostcode, c("0800", "0801"))
  expect_identical(x$ordinaryvotes, c(12, NA))
  expect_identical(x$swing, c(-1.5, NA))
})

test_that("the line that describes the file is optional", {
  a <- aec_read(csv("2025 Federal Election, House", "DivisionID,Enrolment", "1,5"), c("division_id", "enrolment"))
  b <- aec_read(csv("DivisionID,Enrolment", "1,5"), c("division_id", "enrolment"))
  expect_identical(a, b)
  expect_identical(b$enrolment, 5)
})

test_that("a file the AEC has changed gives an error or the same columns", {
  f <- csv("m", "DivisionID,Enrolment,ShoeSize", "1,5,9")
  expect_error(aec_read(f, c("division_id", "turnout")), "turnout", class = "readaec_layout_error")
  expect_named(aec_read(f, c("division_id", "enrolment")), c("division_id", "enrolment"))
})

test_that("a damaged file is an error, and a value that is not a number is reported", {
  cut <- csv("m", "DivisionID,Turnout,Enrolment", "1,4,5", "2,4")
  expect_error(aec_read(cut, "enrolment"), "refresh = TRUE", class = "readaec_layout_error")
  odd <- csv("m", "DivisionID,Enrolment", "1,5", "2,n/a")
  expect_warning(x <- aec_read(odd, "enrolment"), "1 value of enrolment")
  expect_identical(x$enrolment, c(5, NA))
})

test_that("a party has one code in every table", {
  code <- function(party, event_id, surname = "SMITH") {
    aec_one_party(data.frame(party = party, surname = surname), event_id)$party
  }
  # The Greens in Victoria and Country Labor in New South Wales
  expect_identical(code(c("GVIC", "GRN", "CLR", "LP"), 31496), c("GRN", "GRN", "ALP", "LP"))
  # A code that differed at one election only
  expect_identical(code("ARTS", 20499), "TAP")
  expect_identical(code("ARTS", 24310), "ARTS")
  # Parties whose code changed from one election to the next: One Nation, Queensland's
  # Liberal National Party and the Australian Democrats
  expect_identical(code("HAN", 12246), code("ON", 13745))
  expect_identical(code("LNQ", 15508), code("LNP", 17496))
  expect_identical(code("DEM", 17496), code("AUD", 24310))
  expect_identical(code("AUD", 31496), "DEM")
  # Blank is a candidate with no party, except on the row for informal votes
  expect_identical(code(c(NA, NA), 31496, c("SMITH", "Informal")), c("NAFD", NA))
})

test_that("two-party swings are to Labor whichever side the file is about", {
  labor <- "Australian Labor Party Votes,Australian Labor Party Percentage,"
  coalition <- "Liberal/National Coalition Votes,Liberal/National Coalition Percentage,"
  columns <- c("division_id", AEC_TWO_PARTY, "swing")
  a <- aec_alp_swing(aec_read(csv(
    "m", paste0("DivisionID,", labor, coalition, "TotalVotes,Swing"),
    "1,55,55,45,45,100,2.5", "2,55,55,45,45,100,55", "3,0,0,0,0,0,0", "4,55,55,45,45,100,-45"
  ), columns))
  b <- aec_alp_swing(aec_read(csv(
    "m", paste0("DivisionID,", coalition, labor, "TotalVotes,Swing"),
    "1,45,45,55,55,100,-2.5", "2,45,45,55,55,100,45", "3,0,0,0,0,0,0", "4,45,45,55,55,100,45"
  ), columns))
  # The second had no earlier result, the third no votes. In the fourth the swing is
  # the other side's whole share, which comes to the same.
  expect_identical(a$alp_swing, c(2.5, NA, NA, NA))
  expect_identical(b$alp_swing, a$alp_swing)
  expect_identical(b$alp_pct, c(55, 55, NA, 55))
})
