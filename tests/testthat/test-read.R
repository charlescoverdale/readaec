# Turning a file into a table.

csv <- function(..., env = parent.frame()) {
  f <- tempfile(fileext = ".csv")
  writeLines(c(...), f, useBytes = TRUE)
  do.call(on.exit, list(bquote(unlink(.(f))), add = TRUE), envir = env)
  f
}

test_that("the same thing has one name whatever the AEC called it", {
  a <- aec_read(csv("x [Event:1]", "StateAb,DivisionID,DivisionNm,PartyNm,GivenNm,Ticket", "NSW,1,Banks,Labor,Jo,A"))
  b <- aec_read(csv("x", "StateAb,DivisionId,DivisionName,PartyName,GivenNm,Group", "NSW,1,Banks,Labor,Jo,A"))
  expect_identical(names(a), c("state", "division_id", "division", "party_name", "given_name", "group"))
  expect_identical(a, b)
})

test_that("the line describing the file is dropped, and only that", {
  with_line <- aec_read(csv("2025 Federal Election, House", "DivisionID,Enrolment", "1,5"))
  without <- aec_read(csv("DivisionID,Enrolment", "1,5"))
  expect_identical(with_line, without)
  expect_identical(nrow(without), 1L)
})

test_that("codes stay text and counts become numbers", {
  x <- aec_read(csv("m", "StateAb,GivenNm,Ticket,PremisesPostCode,OrdinaryVotes,Swing",
                    "NT,F,T,0800,12,-1.5", "NT,NA,NA,0801,,"))
  expect_identical(x$given_name, c("F", "NA"))
  expect_identical(x$group, c("T", "NA"))
  expect_identical(x$premisespostcode, c("0800", "0801"))
  expect_identical(x$ordinaryvotes, c(12, NA))
  expect_identical(x$swing, c(-1.5, NA))
})

test_that("a number that is not one is reported", {
  f <- csv("m", "DivisionID,Enrolment", "1,5", "2,n/a")
  expect_warning(x <- aec_read(f), "1 value of enrolment")
  expect_identical(x$enrolment, c(5, NA))
})

test_that("a column that has gone is an error, not a column of blanks", {
  f <- csv("m", "DivisionID,Enrolment", "1,5")
  expect_error(aec_read(f, needs = c("division_id", "turnout")), "turnout",
               class = "readaec_layout_error")
})

test_that("a column the AEC adds is kept", {
  x <- aec_read(csv("m", "DivisionID,Enrolment,ShoeSize", "1,5,9"), needs = "enrolment")
  expect_identical(x$shoesize, "9")
})

test_that("accents and apostrophes survive", {
  x <- aec_read(csv("m", "DivisionID,Surname", "1,O'DWYER", "2,NU\u00d1EZ"))
  expect_identical(x$surname, c("O'DWYER", "NU\u00d1EZ"))
})

test_that("a party has one code in every table", {
  code <- function(party, event_id, surname = "SMITH") {
    aec_one_party(data.frame(party = party, surname = surname), event_id)$party
  }
  # The Greens in Victoria and Country Labor in New South Wales
  expect_identical(code(c("GVIC", "GRN", "CLR", "LP"), 31496), c("GRN", "GRN", "ALP", "LP"))
  # Codes that differed at one election only
  expect_identical(code("ARTS", 20499), "TAP")
  expect_identical(code("ARTS", 24310), "ARTS")
  expect_identical(code("FFPA", 31496), "FFP")
  expect_identical(code("NGS", 12246), "NGST")
  # Blank is a candidate with no party, except on the row for informal votes
  expect_identical(code(c(NA, NA), 31496, c("SMITH", "Informal")), c("NAFD", NA))
})

test_that("two-party swings are to Labor whichever side the file is about", {
  heads <- c("Australian Labor Party Votes,Australian Labor Party Percentage",
             "Liberal/National Coalition Votes,Liberal/National Coalition Percentage")
  labor_first <- aec_read(csv("m", paste0("DivisionID,", heads[1], ",", heads[2], ",TotalVotes,Swing"),
                              "1,55,55,45,45,100,2.5", "2,55,55,45,45,100,55", "3,0,0,0,0,0,0"))
  coalition_first <- aec_read(csv("m", paste0("DivisionID,", heads[2], ",", heads[1], ",TotalVotes,Swing"),
                                  "1,45,45,55,55,100,-2.5", "2,45,45,55,55,100,45", "3,0,0,0,0,0,0"))
  a <- aec_alp_swing(labor_first)
  b <- aec_alp_swing(coalition_first)
  expect_identical(a, b)
  # The second had no earlier result, the third no votes
  expect_identical(a$alp_swing, c(2.5, NA, NA))
  expect_identical(a$alp_pct, c(55, 55, NA))
  expect_false("swing" %in% names(a))
})
