# Cuts the AEC's files down to the rows the tests need. The rows are copied as
# they are. Run from the top of the package:
#
#   Rscript data-raw/test_fixtures.R <folder of the AEC's files>
#
# Last run on 28 December 2026 on files from the Internet Archive.

from <- commandArgs(TRUE)[1]
to <- "tests/testthat/fixtures"
unlink(to, recursive = TRUE)
dir.create(to, recursive = TRUE)

# Keep the two heading lines and the lines that match. NULL keeps everything.
cut_file <- function(name, pattern = NULL) {
  file <- paste0(name, ".csv")
  x <- readLines(file.path(from, file), encoding = "UTF-8", warn = FALSE)
  if (!is.null(pattern)) x <- c(x[1:2], grep(pattern, x[-(1:2)], value = TRUE))
  stopifnot(length(x) > 2)
  con <- file(file.path(to, file), "wb")
  on.exit(close(con))
  writeLines(x, con, useBytes = TRUE)
}

general <- c(`2004` = 12246, `2007` = 13745, `2010` = 15508, `2013` = 17496,
             `2016` = 20499, `2019` = 24310, `2022` = 27966, `2025` = 31496)

# Every division, for the national totals and for get_swing()
for (id in general) {
  cut_file(paste0("HouseTppByDivisionDownload-", id))
  cut_file(paste0("HouseMembersElectedDownload-", id))
}
# The AEC's own list of seats that changed hands
for (id in general[-1]) cut_file(paste0("HouseSeatsWhichChangedHandsDownload-", id))

# One or two divisions of the longer files
for (id in general[c("2004", "2022", "2025")]) {
  cut_file(paste0("HouseFirstPrefsByCandidateByVoteTypeDownload-", id), ",Kooyong,|,Canberra,")
}
cut_file("HouseTcpByCandidateByVoteTypeDownload-27966", ",Kooyong,")
cut_file("HouseCandidatesDownload-12246", ",Kooyong,")
cut_file("HouseCandidatesDownload-27966", ",Kooyong,")
cut_file("HouseTurnoutByDivisionDownload-27966", ",Kooyong,|,Canberra,")
cut_file("GeneralPollingPlacesDownload-12246", ",Kooyong,")
# Kooyong, and the places at 0, 0
cut_file("GeneralPollingPlacesDownload-27966", ",Kooyong,|,0(\\.0*)?,0(\\.0*)?$")
cut_file("HouseStateFirstPrefsByPollingPlaceDownload-27966-ACT", ",Canberra,.*(Barton|Braddon)")
cut_file("HouseStateFirstPrefsByPollingPlaceDownload-27966-NT", ",Solomon,.*Bakewell")
cut_file("HouseTcpByCandidateByPollingPlaceDownload-27966", ",Kooyong,")
# Bean has new polling places and ones that took no votes
cut_file("HouseTppByPollingPlaceDownload-27966", ",Bean,|,0,0(\\.00)?,0,0(\\.00)?,0,")

cut_file("SenateCandidatesDownload-27966", "^ACT,")
# Western Australia voted again in 2014 because this result was void
cut_file("SenateCandidatesDownload-17496", "^WA,.*,Y,")
cut_file("SenateCandidatesDownload-17875", ",Y,")

size <- sum(file.size(list.files(to, full.names = TRUE)))
message(length(list.files(to)), " files, ", round(size / 1024), " KB")
