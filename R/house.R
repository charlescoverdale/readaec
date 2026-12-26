# House of Representatives

# Shared by every general election function: the event's file as a table, with
# the year at the end.
aec_election <- function(year, file, refresh, needs, wa_senate = FALSE) {
  event_id <- year_to_event_id(year, wa_senate)
  df <- aec_fetch(event_id, file, refresh, needs = needs)
  df$year <- year
  df
}

# As aec_election(), for files the AEC splits by state.
aec_by_state <- function(event_id, file, state, refresh, needs) {
  states <- aec_states(state)
  parts <- lapply(states, function(s) {
    aec_fetch(event_id, file, refresh, state = s, needs = needs)
  })
  do.call(rbind, parts)
}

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
#'   \item{candidateid, surname, given_name, ballotposition}{The candidate. The
#'     AEC gives candidates new numbers at each election.}
#'   \item{elected, historicelected}{`"Y"` if the candidate won, and if they
#'     held the seat going into the election, otherwise `"N"`. The 2004 files do
#'     not say who held the seat, so `historicelected` is missing there.}
#'   \item{party, party_name}{Party code and name. Group by the code: the names
#'     vary, so that Labor (`"ALP"`) is Australian Labor Party in some states and
#'     Labor in others. The Coalition has several codes: `"LP"`, `"NP"`,
#'     `"LNP"` in Queensland (`"LNQ"` in 2010) and `"CLP"` in the Northern
#'     Territory. `"IND"` is an independent. `"NAFD"` is a candidate with no
#'     party shown, whose `party_name` is missing.}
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
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   fp <- subset(get_fp(2022), formal)
#'   # Labor's share of the national vote
#'   100 * sum(fp$total_votes[fp$party %in% "ALP"]) / sum(fp$total_votes)
#' })
#' options(op)
#' }
get_fp <- function(year, refresh = FALSE) {
  df <- aec_election(year, "HouseFirstPrefsByCandidateByVoteType", refresh, needs = c(
    "state", "division_id", "division", "candidateid", "surname", "given_name",
    "party", "party_name", "total_votes"
  ))
  aec_last(aec_mark_formal(df), "year")
}

# Move a column to the end.
aec_last <- function(df, col) df[c(setdiff(names(df), col), col)]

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
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   tpp <- get_tpp(2022)
#'   # The national result
#'   100 * sum(tpp$alp_votes) / sum(tpp$total_votes)
#' })
#' options(op)
#' }
get_tpp <- function(year, refresh = FALSE) {
  df <- aec_election(year, "HouseTppByDivision", refresh,
                     needs = c("division", "division_id", "state", "party", AEC_TPP_COLUMNS))
  aec_last(aec_alp_swing(df), "year")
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
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   subset(get_tcp(2022), division == "Kooyong")
#' })
#' options(op)
#' }
get_tcp <- function(year, refresh = FALSE) {
  aec_election(year, "HouseTcpByCandidateByVoteType", refresh, needs = c(
    "state", "division_id", "division", "candidateid", "surname", "given_name",
    "party", "party_name", "total_votes"
  ))
}

#' Get the full distribution of preferences by division
#'
#' The count that decides each seat, step by step: who was excluded at each
#' count and where their votes went.
#'
#' At count 0 each candidate holds their first preferences. At each later count
#' the candidate with the fewest votes is excluded and their ballot papers pass
#' to the next preference marked. The last count has two candidates left.
#'
#' The last count gives the same votes as [get_tcp()], except in Kooyong,
#' McMillan and McPherson in 2004 and Wills in 2007, where the AEC's files are out
#' by up to 297 votes.
#'
#' @inheritParams get_fp
#' @return A tibble with four rows per candidate for each count in each
#'   division. `calculationtype` says what `calculationvalue` is:
#'   \item{Preference Count}{votes held after the count}
#'   \item{Preference Percent}{the same as a share of formal votes}
#'   \item{Transfer Count}{votes gained at the count, or lost if negative}
#'   \item{Transfer Percent}{the share of the excluded candidate's votes that
#'     went to this candidate}
#'
#'   The other columns are `state`, `division_id`, `division`, `countnumber`,
#'   `ballotposition`, `candidateid`, `surname`, `given_name`, `party`,
#'   `party_name`, `elected`, `historicelected` and `year`. `party` has the
#'   codes of [get_fp()], not the few this file has of its own, such as
#'   `"GVIC"` for the Greens in Victoria.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   dop <- get_dop(2025)
#'
#'   # The last count in a single seat
#'   mel <- subset(dop, division == "Melbourne" & calculationtype == "Preference Count")
#'   subset(mel, countnumber == max(countnumber) & calculationvalue > 0)
#' })
#' options(op)
#' }
get_dop <- function(year, refresh = FALSE) {
  aec_election(year, "HouseDopByDivision", refresh, needs = c(
    "state", "division_id", "division", "countnumber", "surname", "given_name",
    "party", "party_name", "calculationtype", "calculationvalue"
  ))
}

#' Get first preference votes by polling place
#'
#' @section Which votes are included:
#' The AEC's polling place files hold ordinary votes only: those cast in person
#' for the voter's own division on the day or, from 2010, at an early voting
#' centre. Postal, absent, provisional and other declaration votes are counted
#' for the whole division and belong to no polling place, so rows here do not add
#' up to the result. In 2025 they held 80% of all formal votes. Use [get_fp()]
#' for division totals.
#'
#' @inheritParams get_fp
#' @param state One or more state abbreviations, such as `"VIC"`. `NULL`, the
#'   default, gives all of them, in one file per state.
#' @return A tibble with one row per candidate at each polling place, and one for
#'   informal votes. `formal` is `FALSE` on the rows for informal votes. The
#'   other columns are as in [get_fp()], with `pollingplaceid` and
#'   `pollingplace` added and `ordinaryvotes` the only count. `pollingplaceid`
#'   matches [get_polling_places()].
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_fp_by_booth(2022, state = "TAS")
#' })
#' options(op)
#' }
get_fp_by_booth <- function(year, state = NULL, refresh = FALSE) {
  event_id <- year_to_event_id(year)
  df <- aec_by_state(event_id, "HouseStateFirstPrefsByPollingPlace", state, refresh, needs = c(
    "state", "division_id", "division", "pollingplaceid", "pollingplace",
    "candidateid", "surname", "party", "ordinaryvotes"
  ))
  df <- aec_mark_formal(df)
  df$year <- year
  df
}

#' Get two-candidate preferred votes by polling place
#'
#' @inheritSection get_fp_by_booth Which votes are included
#' @inheritParams get_fp
#' @return A tibble with two rows for each polling place, one for each of the
#'   division's last two candidates. The columns are as in [get_fp_by_booth()],
#'   except `formal`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_tcp_by_booth(2022)
#' })
#' options(op)
#' }
get_tcp_by_booth <- function(year, refresh = FALSE) {
  aec_election(year, "HouseTcpByCandidateByPollingPlace", refresh, needs = c(
    "state", "division_id", "division", "pollingplaceid", "pollingplace",
    "candidateid", "surname", "party", "ordinaryvotes"
  ))
}

#' Get two-party preferred votes by polling place
#'
#' Votes for Labor and for the Coalition at every polling place once preferences
#' are passed on to one or the other.
#'
#' @inheritSection get_fp_by_booth Which votes are included
#' @inheritParams get_fp
#' @return A tibble with one row per polling place:
#'   \item{state, division_id, division, pollingplaceid, pollingplace}{Where the
#'     votes were cast.}
#'   \item{alp_votes, alp_pct, lnp_votes, lnp_pct, total_votes}{Votes and shares
#'     for Labor and for the Coalition, as in [get_tpp()]. The shares are
#'     missing where nobody voted.}
#'   \item{alp_swing}{Swing to Labor in percentage points since the last
#'     election. Missing where the AEC has no earlier result for the polling
#'     place, such as a new one.}
#'   \item{year}{The election year.}
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_tpp_by_booth(2022)
#' })
#' options(op)
#' }
get_tpp_by_booth <- function(year, refresh = FALSE) {
  df <- aec_election(year, "HouseTppByPollingPlace", refresh, needs = c(
    "state", "division_id", "division", "pollingplaceid", "pollingplace", AEC_TPP_COLUMNS
  ))
  aec_last(aec_alp_swing(df), "year")
}

#' Get members elected to the House of Representatives
#'
#' @inheritParams get_fp
#' @return A tibble with one row per seat: `division_id`, `division`, `state`,
#'   `candidateid`, `given_name`, `surname`, `party_name`, `party` and `year`.
#'   These are the members elected on polling day. Later by-elections are in
#'   [list_by_elections()].
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   members <- get_members_elected(2022)
#'   sort(table(members$party), decreasing = TRUE)
#' })
#' options(op)
#' }
get_members_elected <- function(year, refresh = FALSE) {
  aec_election(year, "HouseMembersElected", refresh, needs = c(
    "division_id", "division", "state", "surname", "given_name", "party", "party_name"
  ))
}
