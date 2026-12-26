# Candidates, polling places, enrolment and turnout

#' Get all candidates for an election
#'
#' @param year Election year, from 2004. See [list_elections()]. With
#'   `chamber = "senate"`, 2014 gives the Western Australian Senate election.
#' @param chamber `"house"` or `"senate"`.
#' @inheritParams get_fp
#' @return A tibble with one row per candidate: `state`, `party`, `party_name`,
#'   `candidateid`, `surname`, `given_name`, `elected`, `historicelected` (both
#'   `"Y"` or `"N"`, as in [get_fp()]) and `year`, with `division_id` and
#'   `division` for the House. `party` has the codes of [get_fp()], not the few
#'   this file has of its own, such as `"GVIC"` for the Greens in Victoria.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_candidates(2022)
#'   get_candidates(2022, chamber = "senate")
#' })
#' options(op)
#' }
get_candidates <- function(year, chamber = "house", refresh = FALSE) {
  senate <- aec_choice(chamber, c("house", "senate"), "chamber") == "senate"
  aec_election(
    year, if (senate) "SenateCandidates" else "HouseCandidates", refresh,
    wa_senate = senate,
    needs = c("state", "party", "party_name", "candidateid", "surname", "given_name", "elected")
  )
}

#' Get polling place locations
#'
#' The address and coordinates of every polling place at an election.
#'
#' The rows are not all places people could walk to. `pollingplacetypeid` tells
#' them apart: 1 is a polling place open on the day, 2 a team that visits
#' hospitals, 3 a team that visits remote communities, 4 another mobile team, such
#' as one for prisons, and 5 an early voting centre (from 2010). The AEC does not
#' explain the codes. These meanings are from the names of the places.
#'
#' Most mobile teams have no coordinates. In 2004 nothing does.
#'
#' @inheritParams get_fp
#' @param division One or more division names, such as `"Kooyong"`. `NULL`, the
#'   default, gives every division.
#' @return A tibble with one row per polling place: `state`, `division_id`,
#'   `division`, `pollingplaceid`, `pollingplacetypeid`, `pollingplace`, the
#'   premises' name and address (`premisesnm`, `premisesaddress1` to
#'   `premisesaddress3`, `premisessuburb`, `premisesstateab`,
#'   `premisespostcode`), `latitude`, `longitude` and `year`. A place that
#'   serves several divisions has a row for each.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_polling_places(2022, division = c("Kooyong", "Higgins"))
#' })
#' options(op)
#' }
get_polling_places <- function(year, division = NULL, refresh = FALSE) {
  df <- aec_election(year, "GeneralPollingPlaces", refresh, needs = c(
    "state", "division_id", "division", "pollingplaceid", "pollingplace",
    "premisesnm"
  ))
  # The 2004 file has addresses but no coordinates
  if (!"latitude" %in% names(df)) df$latitude <- rep(NA_real_, nrow(df))
  if (!"longitude" %in% names(df)) df$longitude <- rep(NA_real_, nrow(df))
  # A few are written as 0, 0, which is in the Atlantic
  nowhere <- df$latitude %in% 0 & df$longitude %in% 0
  df$latitude[nowhere] <- NA
  df$longitude[nowhere] <- NA
  df <- aec_last(df, "year")
  aec_keep_divisions(df, division, list(df$division), year)
}

#' Get enrolment by division
#'
#' How many people were on the electoral roll in each division.
#'
#' @inheritParams get_fp
#' @return A tibble with one row per division: `division_id`, `division`,
#'   `state`, `closeofrollsenrolment` (enrolled when the rolls closed), the
#'   additions and deletions made after that (`notebookrolladditions`,
#'   `notebookrolldeletions` and the four `reinstatements` columns),
#'   `enrolment` (the final figure, which turnout is measured against) and
#'   `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_enrolment(2022)
#' })
#' options(op)
#' }
get_enrolment <- function(year, refresh = FALSE) {
  aec_election(year, "GeneralEnrolmentByDivision", refresh,
               needs = c("division_id", "division", "state", "enrolment"))
}

#' Get turnout by division
#'
#' How many people voted for the House of Representatives in each division,
#' including those whose votes were informal.
#'
#' @inheritParams get_fp
#' @return A tibble with one row per division: `division_id`, `division`,
#'   `state`, `enrolment`, `turnout` (people who voted), `turnoutpercentage`,
#'   `turnoutswing` (change in turnout since the election before, in percentage
#'   points) and `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_turnout(2022)
#' })
#' options(op)
#' }
get_turnout <- function(year, refresh = FALSE) {
  aec_election(year, "HouseTurnoutByDivision", refresh, needs = c(
    "division_id", "division", "state", "enrolment", "turnout", "turnoutpercentage"
  ))
}
