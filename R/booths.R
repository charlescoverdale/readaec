# Results by polling place, and where the polling places are

AEC_PLACE <- c("pollingplaceid", "pollingplace")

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
#'   matches [get_polling_places()]. `swing` is as the AEC gives it: at a place with no
#'   earlier result the whole share can appear as the swing, and early voting centres in
#'   2010 are measured from the early votes of the whole division in 2007.
#' @export
#' @examplesIf interactive()
#' get_fp_by_booth(2022, state = "TAS")
get_fp_by_booth <- function(year, state = NULL, refresh = FALSE) {
  event_id <- aec_event(year)
  columns <- c(AEC_WHERE, AEC_PLACE, AEC_WHO, "ordinaryvotes", "swing")
  parts <- lapply(aec_states(state), function(s) {
    aec_table(event_id, "HouseStateFirstPrefsByPollingPlace", columns, refresh, state = s)
  })
  aec_finish(aec_mark_formal(do.call(rbind, parts)), c(columns, "formal"), year)
}

#' Get two-candidate preferred votes by polling place
#'
#' @inheritSection get_fp_by_booth Which votes are included
#' @inheritParams get_fp
#' @return A tibble with two rows for each polling place, one for each of the
#'   division's last two candidates. The columns are as in [get_fp_by_booth()],
#'   except `formal`. `swing` is as the AEC gives it: at a place with no earlier result, or
#'   where the last two candidates are from other parties than last time, the whole share
#'   can appear as the swing. It is missing at early voting centres in 2010, for the reason
#'   in [get_tpp_by_booth()].
#' @export
#' @examplesIf interactive()
#' booths <- get_tcp_by_booth(2022)
#' subset(booths, division == "Kooyong")
get_tcp_by_booth <- function(year, refresh = FALSE) {
  columns <- c(AEC_WHERE, AEC_PLACE, AEC_WHO, "ordinaryvotes", "swing")
  df <- aec_table(aec_event(year), "HouseTcpByCandidateByPollingPlace", columns, refresh)
  df$swing[aec_early_2010(df, year)] <- NA
  aec_finish(df, columns, year)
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
#'     election, as the AEC measures it. See the section on swings.}
#'   \item{year}{The election year.}
#' @section Swings at polling places:
#' Four in five new polling places have a swing, though they have no earlier result.
#' The AEC works out a share for them to start from, and the file does not say how or
#' for which places. So use the swing of a new place with care: [get_polling_places()]
#' for the election before shows whether it was there.
#'
#' For the rest of them the file gives the whole share as the swing, and `alp_swing` is
#' missing. So it is where a side had no votes at all last time, at a few very small
#' places.
#'
#' It is missing for every early voting centre in 2010 ("PPVC" or "PREPOLL" in the
#' name), the first year with a result for each of them. The AEC measured those from the early votes of the whole
#' division in 2007 and, in some divisions, from the wrong side's share: its file has a
#' swing of 45 points against Labor in Mildura, where 2 or 3 is about right.
#'
#' A single row can also have a mistake in the count. In the 2025 file the centre at
#' Wodonga, in Indi, has 1 vote for Labor out of 3,705.
#' @export
#' @examplesIf interactive()
#' booths <- get_tpp_by_booth(2022)
#' subset(booths, division == "Bean")
get_tpp_by_booth <- function(year, refresh = FALSE) {
  columns <- c(AEC_WHERE, AEC_PLACE, AEC_TWO_PARTY)
  df <- aec_table(aec_event(year), "HouseTppByPollingPlace", c(columns, "swing"), refresh)
  df <- aec_alp_swing(df)
  df$alp_swing[aec_early_2010(df, year)] <- NA
  aec_finish(df, c(columns, "alp_swing"), year)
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
#' @param division One or more division names, such as `"Kooyong"`, in capitals
#'   or not. `NULL`, the default, gives every division.
#' @return A tibble with one row per polling place: `state`, `division_id`,
#'   `division`, `pollingplaceid`, `pollingplacetypeid`, `pollingplace`, the
#'   premises' name and address (`premisesnm`, `premisesaddress1` to
#'   `premisesaddress3`, `premisessuburb`, `premisesstateab`,
#'   `premisespostcode`), `latitude`, `longitude` and `year`. A place that
#'   serves several divisions has a row for each.
#' @export
#' @examplesIf interactive()
#' get_polling_places(2022, division = c("Kooyong", "Higgins"))
get_polling_places <- function(year, division = NULL, refresh = FALSE) {
  event_id <- aec_event(year)
  aec_check_division(division)
  columns <- c(
    AEC_WHERE, "pollingplaceid", "pollingplacetypeid", "pollingplace", "premisesnm",
    "premisesaddress1", "premisesaddress2", "premisesaddress3", "premisessuburb",
    "premisesstateab", "premisespostcode", "latitude", "longitude"
  )
  # The 2004 file has addresses but no coordinates
  has <- if (year == 2004) setdiff(columns, c("latitude", "longitude")) else columns
  df <- aec_table(event_id, "GeneralPollingPlaces", has, refresh)
  if (year == 2004) df$latitude <- df$longitude <- NA_real_
  # A few are written as 0, 0, which is in the Atlantic
  nowhere <- df$latitude %in% 0 & df$longitude %in% 0
  df$latitude[nowhere] <- NA
  df$longitude[nowhere] <- NA
  df <- aec_finish(df, columns, year)
  df[aec_in_divisions(division, list(df$division), year), ]
}
