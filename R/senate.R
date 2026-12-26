# Senate

#' Get Senate first preference votes
#'
#' First preference votes for every Senate candidate and party in every state
#' and territory.
#'
#' @section How the rows add up:
#' A Senate voter can mark a party above the line or candidates below it. For
#' each group that had a box above the line, the row with `ballotposition` 0
#' holds the votes marked there. The rows that follow hold the votes for each of the
#' group's candidates below the line. The two never overlap, so a group's vote is
#' the sum of all its rows, and all the rows of a state add to its formal vote.
#' There are no rows for informal votes.
#'
#' Add up by `state` and `group`, not by `party_name`. The rows of one group can
#' have several names: where the Liberals and Nationals run together, the votes
#' above the line are under a joint name and those below it under each party's
#' own. Candidates outside any group are in `"UG"`.
#'
#' @section Western Australia in 2013 and 2014:
#' The Senate result for Western Australia at the 2013 election was declared
#' void in February 2014 and voters went back to the polls on 5 April. The AEC's
#' 2013 files still hold the void result. Use `year = 2014` for the election
#' that replaced it, which has rows for Western Australia only.
#'
#' @param year Election year, from 2004. See [list_elections()]. 2014 gives the
#'   Western Australian Senate election.
#' @inheritParams get_fp
#' @return A tibble with the columns `state`, `group` (the letter above the
#'   party's column on the ballot paper), `candidateid`, `ballotposition`
#'   (within the group), `candidatedetails`, `party_name`, the votes by type as
#'   in [get_fp()], `total_votes` and `year`.
#' @source The AEC's notice of 20 February 2014,
#'   <https://www.aec.gov.au/media/media-releases/2014/02-20.htm>, for the void
#'   result.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   sen <- get_senate(2022)
#'   nsw <- subset(sen, state == "NSW")
#'   votes <- sort(tapply(nsw$total_votes, nsw$group, sum), decreasing = TRUE)
#'   round(100 * head(votes) / sum(votes), 2)
#' })
#' options(op)
#' }
get_senate <- function(year, refresh = FALSE) {
  aec_void_senate(year)
  aec_election(year, "SenateFirstPrefsByStateByVoteType", refresh, wa_senate = TRUE, needs = c(
    "state", "group", "candidateid", "ballotposition", "candidatedetails",
    "party_name", "total_votes"
  ))
}

# Tell anyone who asks for 2013 that part of it did not stand.
aec_void_senate <- function(year) {
  if (identical(as.numeric(year), 2013)) {
    cli::cli_inform(c(
      "!" = "The 2013 Senate result for Western Australia was declared void. Use {.code year = 2014} for the election that replaced it."
    ))
  }
}

#' Get senators elected
#'
#' The senators elected at each election, in the order they were elected within
#' each state or territory.
#'
#' @inheritSection get_senate Western Australia in 2013 and 2014
#' @inheritParams get_senate
#' @return A tibble with one row per senator: `state`, `given_name`, `surname`,
#'   `party_name`, `party`, `elected_order` and `year`. Most elections fill 40 of
#'   the 76 seats. The double dissolution of 2016 filled them all.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_senators_elected(2025)
#' })
#' options(op)
#' }
get_senators_elected <- function(year, refresh = FALSE) {
  aec_void_senate(year)
  aec_election(year, "SenateSenatorsElected", refresh, wa_senate = TRUE, needs = c(
    "state", "given_name", "surname", "party", "party_name", "elected_order"
  ))
}
