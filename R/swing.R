# Swing between elections

# Divisions given a new name at a redistribution, with the first election held
# under it. In 2010 and 2016 New South Wales lost a division and the AEC kept
# its name by giving it to another: the division called Reid was abolished and
# Lowe became Reid, and the division called Hunter was abolished and Charlton
# became Hunter.
#
# Sources, all from the AEC and read on 28 December 2026:
#   NSW 2009  final report of the redistribution, October 2009, paragraph 38
#   NSW 2016  final report of the redistribution, February 2016, chapter 2
#   ACT 2016  2016 profile of the division of Fenner
#   TAS 2017  media release of 27 September 2017
#   VIC 2018  report of the augmented Electoral Commission, August 2018, summary
#   SA 2018   final report of the redistribution, July 2018
AEC_RENAMED <- data.frame(
  first = c(2010, 2010, 2016, 2016, 2016, 2019, 2019, 2019, 2019, 2019, 2019),
  state = c("NSW", "NSW", "NSW", "NSW", "ACT", "VIC", "VIC", "VIC", "VIC", "TAS", "SA"),
  old = c("Lowe", "Prospect", "Charlton", "Throsby", "Fraser", "Batman", "McMillan",
          "Melbourne Ports", "Murray", "Denison", "Wakefield"),
  new = c("Reid", "McMahon", "Hunter", "Whitlam", "Fenner", "Cooper", "Monash",
          "Macnamara", "Nicholls", "Clark", "Spence"),
  stringsAsFactors = FALSE
)

# For each division at one election, its row at the next one. The AEC's own
# numbers cannot be used: it gave renamed divisions new numbers in 2010 and 2019
# and kept the old ones in 2016, and Corangamite got a new one in 2022 with no
# change of name.
aec_match_next <- function(now, later, year_later) {
  key <- function(name, state) paste(tolower(name), state)
  renamed <- AEC_RENAMED[AEC_RENAMED$first == year_later, ]
  name <- key(now$division, now$state)
  # A name that was handed on belongs to the division it was handed to
  hit <- match(name, key(renamed$old, renamed$state))
  taken <- name %in% key(renamed$new, renamed$state)
  target <- name
  target[!is.na(hit)] <- key(renamed$new, renamed$state)[hit[!is.na(hit)]]
  target[taken & is.na(hit)] <- NA
  match(target, key(later$division, later$state))
}

# The party that won, with the codes the AEC has used for one party made the
# same. The Liberals and Nationals of Queensland merged in 2008. The AEC wrote
# the merged party as LNQ in 2010 and as LNP since. Members elected for either
# party in 2004 and 2007 count as the merged party's.
aec_same_party <- function(party, state, year) {
  merged <- party %in% c("LNQ", "LNP") |
    (state %in% "QLD" & year < 2010 & party %in% c("LP", "NP"))
  ifelse(merged, "LNP", party)
}

#' Compare two elections, division by division
#'
#' The change in the two-party preferred vote between any two federal elections,
#' and whether each seat changed hands.
#'
#' @section Boundary changes:
#' Boundaries are redrawn between elections, so a division is not always the
#' same place at both. `alp_swing` and `lnp_swing` are the plain change in the
#' published shares and take no account of that. For two elections in a row,
#' `aec_alp_swing` is the swing the AEC publishes, which it measures from the
#' result it works out for the earlier election on the new boundaries. Prefer it
#' where `redistribution_flag` is `TRUE`: the plain change can even have the
#' wrong sign, as in Riverina from 2022 to 2025 (2.23 against the AEC's -2.91).
#'
#' `redistribution_flag` is `TRUE` where the division did not exist at one of the
#' two elections, or where the AEC's swing differs from the plain change by more
#' than 0.1 points at any election along the way. A redrawn boundary that made
#' no more difference than that is not flagged.
#'
#' @section Renamed divisions:
#' A division that was given a new name is followed from the old name to the new
#' one, for example Batman to Cooper in 2019. In 2010 the name Reid passed to the
#' division that had been Lowe, and in 2016 the name Hunter passed to the one
#' that had been Charlton. The divisions first called Reid and Hunter were
#' abolished. They have rows of their own that end there.
#'
#' @section Seats that changed hands:
#' `winner_from` and `winner_to` are the parties that won on the two polling
#' days, from [get_members_elected()], so seats won by independents and small
#' parties are right. By-elections in between are not considered. `seat_changed`
#' compares the two parties. Queensland's Liberals, Nationals and Liberal
#' National Party count as one party throughout. Elsewhere a seat that passed
#' from the Liberals to the Nationals counts as changed. So does a seat whose
#' member changed party and won again, such as Kennedy in 2013 and Calare in
#' 2025. A seat passed from one independent to another counts as unchanged. For
#' two elections in a row the result matches the AEC's own list of seats that
#' changed hands, apart from Kennedy in 2013, which the AEC leaves out.
#'
#' @param from,to The two election years, earlier first. See
#'   [list_elections()].
#' @param division One or more division names to keep, in capitals or not. A
#'   renamed division can be given by either name. `NULL`, the default, keeps
#'   them all.
#' @param state One or more state abbreviations to keep, such as `"VIC"`. `NULL`,
#'   the default, keeps them all.
#' @inheritParams get_fp
#'
#' @return A tibble with one row per division, largest swing first:
#'   \item{division}{Name at the later election, or at the earlier one if the
#'     division has gone.}
#'   \item{division_from}{Name at the earlier election.}
#'   \item{division_id}{The AEC's number for it, from the same election as
#'     `division`.}
#'   \item{state}{State abbreviation.}
#'   \item{alp_pct_from, alp_pct_to, alp_swing}{Labor's two-party share at each
#'     election and the change, in percentage points.}
#'   \item{aec_alp_swing}{The AEC's swing to Labor, allowing for new boundaries.
#'     Missing unless the two elections were one after the other.}
#'   \item{lnp_pct_from, lnp_pct_to, lnp_swing}{The same for the Coalition.}
#'   \item{winner_from, winner_to}{Party that won the seat, as the AEC wrote it
#'     at the time.}
#'   \item{tpp_leader_from, tpp_leader_to}{Side ahead on the two-party count:
#'     `"ALP"`, or `"LNP"` for the Coalition. Not always the side that won.}
#'   \item{seat_changed}{`TRUE` if a different party won. Missing where the
#'     division did not exist at both elections.}
#'   \item{redistribution_flag}{`TRUE` if the division's boundaries changed
#'     enough to matter: see the section on boundary changes. Missing where the
#'     AEC's file has no swing to compare with.}
#'   \item{year_from, year_to}{The two years.}
#'
#' @export
#' @examplesIf interactive()
#' # Every division, 2022 to 2025
#' get_swing(2022, 2025)
#'
#' # Two states
#' get_swing(2022, 2025, state = c("VIC", "NSW"))
#'
#' # One seat over a longer period
#' get_swing(2013, 2025, division = "Kooyong")
get_swing <- function(from, to, division = NULL, state = NULL, refresh = FALSE) {
  aec_event(from, "from")
  aec_event(to, "to")
  if (from >= to) {
    aec_abort("{.arg from} must be an earlier year than {.arg to}.", "readaec_input_error")
  }
  states <- aec_states(state)
  aec_check_division(division)

  held <- aec_elections$year[aec_elections$year >= from & aec_elections$year <= to]
  tpp <- lapply(held, get_tpp, refresh = refresh)
  first <- tpp[[1L]]
  last <- tpp[[length(tpp)]]

  # Follow each division of the first election through to the last
  row <- seq_len(nrow(first))
  moved <- rep(FALSE, nrow(first))
  for (i in seq_along(held)[-1L]) {
    now <- tpp[[i - 1L]]
    later <- tpp[[i]]
    next_row <- aec_match_next(now, later, held[i])[row]
    plain <- later$alp_pct[next_row] - now$alp_pct[row]
    # TRUE if any step moved, otherwise missing if any step cannot be told
    moved <- moved | round(abs(plain - later$alp_swing[next_row]), 2) > 0.1
    row <- next_row
  }

  new <- setdiff(seq_len(nrow(last)), row)
  a <- c(seq_len(nrow(first)), rep(NA_integer_, length(new)))
  b <- c(row, new)
  gone <- is.na(b)
  pick <- function(col) ifelse(gone, first[[col]][a], last[[col]][b])

  winner <- function(df, year) {
    m <- get_members_elected(year, refresh = refresh)
    m$party[match(df$division_id, m$division_id)]
  }
  leader <- function(pct) ifelse(pct > 50, "ALP", ifelse(pct < 50, "LNP", NA))

  df <- data.frame(
    division = pick("division"),
    division_from = first$division[a],
    division_id = pick("division_id"),
    state = pick("state"),
    alp_pct_from = first$alp_pct[a],
    alp_pct_to = last$alp_pct[b],
    stringsAsFactors = FALSE
  )
  df$alp_swing <- round(df$alp_pct_to - df$alp_pct_from, 2)
  df$aec_alp_swing <- if (length(held) == 2L) last$alp_swing[b] else NA_real_
  df$lnp_pct_from <- first$lnp_pct[a]
  df$lnp_pct_to <- last$lnp_pct[b]
  df$lnp_swing <- round(df$lnp_pct_to - df$lnp_pct_from, 2)
  df$winner_from <- winner(first, from)[a]
  df$winner_to <- winner(last, to)[b]
  df$tpp_leader_from <- leader(df$alp_pct_from)
  df$tpp_leader_to <- leader(df$alp_pct_to)
  df$seat_changed <- aec_same_party(df$winner_from, df$state, from) !=
    aec_same_party(df$winner_to, df$state, to)
  df$redistribution_flag <- ifelse(is.na(a) | gone, TRUE, moved[a])
  df$year_from <- as.numeric(from)
  df$year_to <- as.numeric(to)

  keep <- df$state %in% states &
    aec_in_divisions(division, list(df$division, df$division_from), paste(from, "or", to))
  if (!any(keep)) {
    aec_abort("None of the divisions in {.arg division} is in {.or {.val {states}}}.",
              "readaec_input_error")
  }
  largest_first <- order(-abs(df$alp_swing))
  df <- df[largest_first[keep[largest_first]], ]
  row.names(df) <- NULL
  aec_tibble(df)
}
