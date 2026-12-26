# By-elections

# Dates checked against the AEC's list of by-elections
# (www.aec.gov.au/elections/supplementary_by_elections/) and event numbers
# against its list of results (results.aec.gov.au) on 26 December 2026.
aec_by_elections <- data.frame(
  division = c(
    "Farrer", "Cook", "Dunkley", "Fadden", "Aston",
    "Groom", "Eden-Monaro", "Wentworth",
    "Perth", "Mayo", "Longman", "Fremantle", "Braddon",
    "Batman", "Bennelong", "New England",
    "North Sydney", "Canning", "Griffith",
    "Bradfield", "Higgins", "Lyne", "Mayo", "Gippsland",
    "Werriwa"
  ),
  state = c(
    "NSW", "NSW", "VIC", "QLD", "VIC",
    "QLD", "NSW", "NSW",
    "WA", "SA", "QLD", "WA", "TAS",
    "VIC", "NSW", "NSW",
    "NSW", "WA", "QLD",
    "NSW", "VIC", "NSW", "SA", "VIC",
    "NSW"
  ),
  date = as.Date(c(
    "2026-05-09", "2024-04-13", "2024-03-02", "2023-07-15", "2023-04-01",
    "2020-11-28", "2020-07-04", "2018-10-20",
    "2018-07-28", "2018-07-28", "2018-07-28", "2018-07-28", "2018-07-28",
    "2018-03-17", "2017-12-16", "2017-12-02",
    "2015-12-05", "2015-09-19", "2014-02-08",
    "2009-12-05", "2009-12-05", "2008-09-06", "2008-09-06", "2008-06-28",
    "2005-03-19"
  )),
  event_id = c(
    31633, 29807, 29778, 29422, 28791,
    25881, 25820, 22844,
    22696, 22695, 22694, 22693, 22692,
    21751, 21379, 21364,
    19402, 18126, 17552,
    14357, 14358, 13827, 13826, 13813,
    12426
  ),
  # The AEC has no files for Werriwa
  has_downloads = c(rep(TRUE, 24), FALSE),
  stringsAsFactors = FALSE
)

#' List federal by-elections
#'
#' House of Representatives by-elections since 2005 that are on the AEC's results
#' site.
#'
#' @return A data frame with one row for each of 25 by-elections, latest first:
#'   `division`, `state`, `date`, `year`, `event_id` (the AEC's number) and
#'   `has_downloads`, which is `TRUE` for the 24 this package has results for.
#'   There are none for Werriwa in 2005.
#' @source Australian Electoral Commission,
#'   <https://www.aec.gov.au/elections/supplementary_by_elections/>.
#' @export
#' @examples
#' list_by_elections()
list_by_elections <- function() {
  df <- aec_by_elections
  df$year <- as.integer(format(df$date, "%Y"))
  df[, c("division", "state", "date", "year", "event_id", "has_downloads")]
}

# The one by-election a call is about.
by_election_lookup <- function(division, year = NULL) {
  if (!is.character(division) || length(division) != 1L || is.na(division)) {
    aec_abort("{.arg division} must be one division name, such as {.val Dunkley}.",
              "readaec_input_error")
  }
  if (!is.null(year) && (!is.numeric(year) || length(year) != 1L || is.na(year))) {
    aec_abort("{.arg year} must be one year, or NULL.", "readaec_input_error")
  }
  df <- list_by_elections()
  match <- df[tolower(df$division) == tolower(trimws(division)), ]
  if (nrow(match) == 0) {
    aec_abort(
      "There is no by-election for {.val {division}} on the AEC's results site. See {.fn list_by_elections}.",
      "readaec_input_error"
    )
  }
  if (!is.null(year)) {
    held <- match$year
    match <- match[match$year == year, ]
    if (nrow(match) == 0) {
      aec_abort("There was no {division} by-election in {year}. There was one in {.or {held}}.",
                "readaec_input_error")
    }
  }
  if (nrow(match) > 1) {
    aec_abort(
      "There were {division} by-elections in {.and {match$year}}. Say which with {.arg year}.",
      "readaec_input_error"
    )
  }
  if (!match$has_downloads) {
    aec_abort("The AEC has no results files for the {match$year} {division} by-election.",
              "readaec_input_error")
  }
  match
}

# One of a by-election's files, with the polling day at the end.
aec_by_election <- function(division, year, file, refresh, needs, by_state = FALSE) {
  be <- by_election_lookup(division, year)
  df <- aec_fetch(be$event_id, file, refresh, state = if (by_state) be$state, needs = needs)
  df$date <- be$date
  df
}

#' Get the final result of a by-election
#'
#' Every candidate's votes with all types of vote included, and the count between
#' the last two. The figures come with the package, so this works without a
#' connection.
#'
#' The AEC's downloadable files for by-elections give votes only by polling
#' place, which leaves out postal and other declaration votes: see
#' [get_by_election_fp()]. The full result is only on its web pages. This table
#' was copied from those pages. Its ordinary votes match the files for all 21
#' by-elections where the two could be compared (not Aston, Fadden or Farrer).
#'
#' @param division Division name, such as `"Dunkley"`.
#' @param year Year of the by-election. Only needed for a division that has had
#'   more than one (Mayo, in 2008 and 2018).
#' @return A tibble with one row per candidate, in ballot paper order, and one
#'   for informal votes:
#'   \item{division, state, date}{The by-election.}
#'   \item{surname, given_name, party_name}{The candidate, and their party as the
#'     AEC names it.}
#'   \item{elected}{`"Y"` for the winner, otherwise `"N"`.}
#'   \item{ordinaryvotes, absentvotes, provisionalvotes, prepollvotes,
#'     postalvotes, total_votes}{First preference votes by type, as in
#'     [get_fp()].}
#'   \item{tcp_votes}{Votes on the two-candidate count, for the last two
#'     candidates. Missing for the others.}
#'   \item{formal}{`FALSE` on the row for informal votes.}
#' @source Australian Electoral Commission, results page for each by-election at
#'   <https://results.aec.gov.au>.
#' @export
#' @examples
#' dunkley <- get_by_election_result("Dunkley")
#' dunkley[c("surname", "party_name", "total_votes", "tcp_votes")]
get_by_election_result <- function(division, year = NULL) {
  be <- by_election_lookup(division, year)
  x <- aec_by_election_results[aec_by_election_results$event_id == be$event_id, ]
  df <- data.frame(division = be$division, state = be$state, date = be$date,
                   x[names(x) != "event_id"], stringsAsFactors = FALSE)
  row.names(df) <- NULL
  class(df) <- c("tbl_df", "tbl", "data.frame")
  df
}

#' Get by-election first preference votes by polling place
#'
#' @section Which votes are included:
#' The AEC's polling place files hold ordinary votes only: those cast in person
#' for the voter's own division, on the day or at an early voting centre. Postal
#' and other declaration votes are left out, so rows here do not add up to the
#' result. In Dunkley in 2024 they hold 39,033 of the winner's 48,019 votes on the
#' two-candidate count. The final result is in [get_by_election_result()].
#'
#' @inheritParams get_by_election_result
#' @inheritParams get_fp
#' @return A tibble with one row per candidate at each polling place, and one for
#'   informal votes, with the columns of [get_fp_by_booth()] and `date`, the
#'   polling day, in place of `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_by_election_fp("Dunkley")
#' })
#' options(op)
#' }
get_by_election_fp <- function(division, year = NULL, refresh = FALSE) {
  df <- aec_by_election(
    division, year, "HouseStateFirstPrefsByPollingPlace", refresh, by_state = TRUE,
    needs = c("state", "division_id", "division", "pollingplaceid", "pollingplace",
              "candidateid", "surname", "party", "ordinaryvotes")
  )
  aec_last(aec_mark_formal(df), "date")
}

#' Get by-election two-candidate preferred votes by polling place
#'
#' @inheritSection get_by_election_fp Which votes are included
#' @inheritParams get_by_election_fp
#' @return A tibble with two rows for each polling place, one for each of the last
#'   two candidates, with the columns of [get_tcp_by_booth()] and `date`, the
#'   polling day, in place of `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_by_election_tcp("Mayo", year = 2018)
#' })
#' options(op)
#' }
get_by_election_tcp <- function(division, year = NULL, refresh = FALSE) {
  aec_by_election(
    division, year, "HouseTcpByCandidateByPollingPlace", refresh,
    needs = c("state", "division_id", "division", "pollingplaceid", "pollingplace",
              "candidateid", "surname", "party", "ordinaryvotes")
  )
}

#' Get by-election two-party preferred votes by polling place
#'
#' Votes for Labor and for the Coalition at every polling place once preferences
#' are passed on to one or the other. Where the last two candidates were not
#' Labor and the Coalition this is not the count that decided the seat: use
#' [get_by_election_tcp()].
#'
#' @inheritSection get_by_election_fp Which votes are included
#' @inheritParams get_by_election_fp
#' @return A tibble with one row per polling place, with the columns of
#'   [get_tpp_by_booth()] and `date`, the polling day, in place of `year`.
#'   `alp_swing` is the swing to Labor since the last general election.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_by_election_tpp("Dunkley")
#' })
#' options(op)
#' }
get_by_election_tpp <- function(division, year = NULL, refresh = FALSE) {
  df <- aec_by_election(
    division, year, "HouseTppByPollingPlace", refresh,
    needs = c("state", "division_id", "division", "pollingplaceid", "pollingplace",
              AEC_TPP_COLUMNS)
  )
  aec_last(aec_alp_swing(df), "date")
}

#' Get by-election candidates
#'
#' @inheritParams get_by_election_fp
#' @return A tibble with one row per candidate, with the columns of
#'   [get_candidates()] and `date`, the polling day, in place of `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_by_election_candidates("Dunkley")
#' })
#' options(op)
#' }
get_by_election_candidates <- function(division, year = NULL, refresh = FALSE) {
  aec_by_election(
    division, year, "HouseCandidates", refresh,
    needs = c("state", "division_id", "division", "candidateid", "surname",
              "given_name", "party", "party_name", "elected")
  )
}
