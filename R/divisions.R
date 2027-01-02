# House of Representatives results by division

# The columns of the AEC's files, by the names they have here
AEC_WHERE <- c("state", "division_id", "division")
AEC_WHO <- c("candidateid", "surname", "given_name", "ballotposition", "elected",
             "historicelected", "party", "party_name")
AEC_VOTES <- c("ordinaryvotes", "absentvotes", "provisionalvotes", "prepollvotes",
               "postalvotes", "total_votes", "swing")
AEC_TWO_PARTY <- c("alp_votes", "alp_pct", "lnp_votes", "lnp_pct", "total_votes")

#' Get first preference votes by division
#'
#' Every candidate's first preference votes in every division, split by how
#' they were cast.
#'
#' @section Informal votes:
#' The AEC's file has a row in each division for informal votes: ballot papers
#' that were not filled in properly and so do not count. `formal` is `FALSE` on
#' those rows. Leave them out before working out a share of the vote:
#' `subset(get_fp(2025), formal)`.
#'
#' @param year Election year, from 2004. See [list_elections()].
#' @param refresh If `TRUE`, download the file again even if there is a recent
#'   copy on this computer. Useful while votes are being counted.
#' @return A tibble with one row per candidate and one for informal votes in
#'   each division:
#'   \item{state, division_id, division}{The division, with the AEC's number for
#'     it.}
#'   \item{candidateid, surname, given_name, ballotposition}{The candidate. Most
#'     people who stand again get a new number, so do not match candidates between
#'     elections by `candidateid`.}
#'   \item{elected, historicelected}{`"Y"` if the candidate won, and if they were
#'     a member going into the election, otherwise `"N"`. A member who moved to
#'     another seat has `"Y"` there too: Julia Banks, the member for Chisholm, in
#'     Flinders in 2019. The 2004 files do not say who was a member, so
#'     `historicelected` is missing there.}
#'   \item{party, party_name}{Party code and name. Group by the code: the names
#'     vary, so that Labor (`"ALP"`) is Australian Labor Party in some states and
#'     Labor in others. One Nation, Queensland's Liberal National Party
#'     and the Australian Democrats have one code throughout, though the AEC changed
#'     theirs: `"ON"` (`HAN` in the AEC's files for 2004), `"LNP"` (`LNQ` in 2010)
#'     and `"DEM"` (`AUD` from 2019). A party that took a new name can have two codes:
#'     the Liberal Democrats are `"LDP"` to 2022 and `"LTP"`, for Libertarian, in 2025.
#'     The Coalition has several codes: `"LP"`, `"NP"`, `"LNP"` in Queensland
#'     and `"CLP"` in the Northern Territory.
#'     `"IND"` is an independent. `"NAFD"` is a candidate with no party shown,
#'     whose `party_name` is missing.}
#'   \item{ordinaryvotes, absentvotes, provisionalvotes, prepollvotes,
#'     postalvotes}{Votes by type. From 2010, ordinary votes include early votes
#'     cast in person for the voter's own division, and `prepollvotes` are the
#'     other early votes. Before 2010 `prepollvotes` are all of the early votes.}
#'   \item{total_votes}{All of the candidate's votes.}
#'   \item{swing}{Change in the party's share of the vote since the election
#'     before, in percentage points, as the AEC gives it. A party that did not
#'     stand last time counts as having had nought.}
#'   \item{formal}{`FALSE` on the rows for informal votes.}
#'   \item{year}{The election year.}
#' @export
#' @examplesIf interactive()
#' fp <- subset(get_fp(2022), formal)
#'
#' # Labor's share of the national vote
#' 100 * sum(fp$total_votes[fp$party == "ALP"]) / sum(fp$total_votes)
get_fp <- function(year, refresh = FALSE) {
  columns <- c(AEC_WHERE, AEC_WHO, AEC_VOTES)
  df <- aec_table(aec_event(year), "HouseFirstPrefsByCandidateByVoteType", columns, refresh)
  aec_finish(aec_mark_formal(df), c(columns, "formal"), year)
}

#' Get two-candidate preferred votes by division
#'
#' Votes for the last two candidates in every division, once the preferences of
#' all the others are passed on. The one with more votes wins the seat.
#'
#' @inheritParams get_fp
#' @return A tibble with two rows per division and the columns of [get_fp()],
#'   except `formal`. `swing` is as the AEC gives it: where the last two
#'   candidates came from different parties last time, a candidate's whole share
#'   can appear as the swing.
#' @export
#' @examplesIf interactive()
#' subset(get_tcp(2022), division == "Kooyong")
get_tcp <- function(year, refresh = FALSE) {
  columns <- c(AEC_WHERE, AEC_WHO, AEC_VOTES)
  df <- aec_table(aec_event(year), "HouseTcpByCandidateByVoteType", columns, refresh)
  aec_finish(df, columns, year)
}

#' Get two-party preferred votes by division
#'
#' Votes for Labor and for the Coalition in every division once preferences are
#' passed on to one or the other, whoever the last two candidates were.
#'
#' @section Swing:
#' The AEC gives one swing for each division. In some years it is the swing to
#' Labor and in others the swing to the Coalition, depending on which was in
#' government. `alp_swing` is the swing to Labor in every year. It is measured
#' from the result the AEC works out for the last election on the present
#' boundaries, so it differs from the change in `alp_pct` where boundaries have
#' moved. It is missing in the few divisions where the AEC's file has no
#' earlier result (Whitlam in 2019; Bendigo, Brisbane and Nicholls in 2025).
#'
#' @inheritParams get_fp
#' @return A tibble with one row per division:
#'   \item{division, division_id, state}{The division.}
#'   \item{party}{Code of the party that leads the two-party count. This is not
#'     always the party that won the seat: see [get_members_elected()].}
#'   \item{alp_votes, alp_pct}{Labor's two-party votes and share.}
#'   \item{lnp_votes, lnp_pct}{The Coalition's. Here `lnp` stands for the
#'     Liberal and National parties together, not only Queensland's Liberal
#'     National Party.}
#'   \item{total_votes}{Formal votes.}
#'   \item{alp_swing}{Swing to Labor in percentage points. Negative is a swing to
#'     the Coalition.}
#'   \item{year}{The election year.}
#' @export
#' @examplesIf interactive()
#' tpp <- get_tpp(2022)
#'
#' # The national result
#' 100 * sum(tpp$alp_votes) / sum(tpp$total_votes)
get_tpp <- function(year, refresh = FALSE) {
  columns <- c("division", "division_id", "state", "party", AEC_TWO_PARTY)
  df <- aec_table(aec_event(year), "HouseTppByDivision", c(columns, "swing"), refresh)
  aec_finish(aec_alp_swing(df), c(columns, "alp_swing"), year)
}

#' Get members elected to the House of Representatives
#'
#' @inheritParams get_fp
#' @return A tibble with one row per seat: `division_id`, `division`, `state`,
#'   `candidateid`, `given_name`, `surname`, `party_name`, `party`, `partyab`
#'   and `year`. `partyab` is the same as `party`: versions up to 0.2.1 had only
#'   that name, and it is kept so that older code still works. These are the
#'   members elected on polling day, not those who won later by-elections.
#' @export
#' @examplesIf interactive()
#' members <- get_members_elected(2022)
#' sort(table(members$party), decreasing = TRUE)
get_members_elected <- function(year, refresh = FALSE) {
  columns <- c("division_id", "division", "state", "candidateid", "given_name",
               "surname", "party_name", "party")
  df <- aec_table(aec_event(year), "HouseMembersElected", columns, refresh)
  df$partyab <- df$party
  aec_finish(df, c(columns, "partyab"), year)
}

#' Get everyone who stood at an election
#'
#' @section Western Australia's senators in 2013:
#' The Senate result for Western Australia at the 2013 election was declared
#' void in February 2014, and voters went back to the polls on 5 April. In the
#' AEC's 2013 file `elected` still marks the winners of the void election. Use
#' `year = 2014` for the election that replaced it, which has rows for Western
#' Australia only.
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
#' @source The AEC's notice of 20 February 2014,
#'   <https://www.aec.gov.au/media/media-releases/2014/02-20.htm>, for the void
#'   result.
#' @export
#' @examplesIf interactive()
#' house <- get_candidates(2022)
#' subset(house, division == "Kooyong")
#'
#' senate <- get_candidates(2022, chamber = "senate")
#' subset(senate, elected == "Y" & state == "ACT")
get_candidates <- function(year, chamber = "house", refresh = FALSE) {
  if (!is.character(chamber) || length(chamber) != 1L ||
      !tolower(trimws(chamber)) %in% c("house", "senate")) {
    aec_abort("{.arg chamber} must be {.val house} or {.val senate}.", "readaec_input_error")
  }
  senate <- tolower(trimws(chamber)) == "senate"
  event_id <- aec_event(year, wa_senate = senate)
  if (senate && year == 2013) {
    cli::cli_inform(c(
      "!" = "Western Australia's 2013 Senate result was declared void. Use {.code year = 2014} for the election that replaced it."
    ))
  }
  columns <- c(
    "state", if (!senate) c("division_id", "division"), "party", "party_name",
    "candidateid", "surname", "given_name", "elected", "historicelected"
  )
  file <- if (senate) "SenateCandidates" else "HouseCandidates"
  aec_finish(aec_table(event_id, file, columns, refresh), columns, year)
}

#' Get turnout by division
#'
#' How many people voted for the House of Representatives in each division,
#' including those whose votes were informal.
#'
#' @inheritParams get_fp
#' @return A tibble with one row per division: `division_id`, `division`,
#'   `state`, `enrolment` (people on the roll), `turnout` (people who voted),
#'   `turnoutpercentage`, `turnoutswing` (the AEC's own figure for the change in
#'   turnout, in percentage points: see below) and `year`.
#' @section Change in turnout:
#' Do not use `turnoutswing` where boundaries have moved. The AEC measures it from
#' an estimate of turnout last time, and some of the estimates are too low: those
#' for New South Wales, Victoria, Western Australia and the Northern Territory in
#' 2025, and for Western Australia in 2016. Greenway has a rise of 12.8 points in
#' 2025, when its turnout went from 91.4 to 92.9 per cent. Across Australia
#' `turnoutswing` averages 2.5 points that year, and turnout rose by 0.9. Compare
#' `turnoutpercentage` at the two elections instead.
#' @export
#' @examplesIf interactive()
#' turnout <- get_turnout(2022)
#' head(turnout[order(turnout$turnoutpercentage), ])
get_turnout <- function(year, refresh = FALSE) {
  columns <- c("division_id", "division", "state", "enrolment", "turnout",
               "turnoutpercentage", "turnoutswing")
  aec_finish(aec_table(aec_event(year), "HouseTurnoutByDivision", columns, refresh),
             columns, year)
}
