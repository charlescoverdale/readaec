# Referendums

aec_referendums <- data.frame(
  year = 2023,
  event_id = 29581,
  date = as.Date("2023-10-14"),
  description = "Aboriginal and Torres Strait Islander Voice",
  stringsAsFactors = FALSE
)

# The AEC's final result. None of its files has the votes for Yes and No with
# postal and other declaration votes included, so the figures are kept here.
# Source: https://results.aec.gov.au/29581/Website/ReferendumNationalResults-29581.htm
# as updated on 2 November 2023, from the Internet Archive on 26 December 2026.
# The enrolment figures are from the page for each state.
aec_referendum_result_2023 <- data.frame(
  state = c("NSW", "VIC", "QLD", "SA", "WA", "TAS", "NT", "ACT", "National"),
  yes_votes = c(2058764, 1846623, 1010416, 417745, 582077, 152171, 43076, 176022, 6286894),
  no_votes = c(2957880, 2180851, 2167957, 748318, 1002740, 218425, 65429, 111192, 9452792),
  informal_votes = c(57285, 39038, 27266, 11478, 13454, 3967, 820, 2237, 155545),
  stringsAsFactors = FALSE
)

#' List available referendums
#'
#' @return A data frame with one row per referendum with results on the AEC's
#'   results site, and the columns `year`, `date`, `event_id` and
#'   `description`.
#' @export
#' @examples
#' list_referendums()
list_referendums <- function() {
  aec_referendums
}

referendum_event_id <- function(year) {
  if (!is.numeric(year) || length(year) != 1L || is.na(year) ||
      !year %in% aec_referendums$year) {
    aec_abort(
      "{.arg year} must be a referendum year with results: {.or {aec_referendums$year}}. See {.fn list_referendums}.",
      "readaec_input_error"
    )
  }
  aec_referendums$event_id[aec_referendums$year == year]
}

#' Get the final result of a referendum
#'
#' Votes for Yes and No in each state and territory and nationally, with every
#' type of vote included. The figures come with the package, so this works
#' without a connection.
#'
#' The AEC's downloadable files give Yes and No votes only by polling place,
#' which leaves out postal and other declaration votes: see
#' [get_referendum_by_booth()].
#'
#' @param year Referendum year. See [list_referendums()].
#' @return A tibble with one row for each state and territory and one, with
#'   `state` equal to `"National"`, for Australia: `yes_votes`, `yes_pct`,
#'   `no_votes`, `no_pct`, `informal_votes`, `total_votes` and `year`. The
#'   percentages are shares of the formal votes, which are Yes and No together.
#' @source Australian Electoral Commission, 2023 Referendum, National results,
#'   <https://results.aec.gov.au/29581/Website/ReferendumNationalResults-29581.htm>.
#' @export
#' @examples
#' get_referendum_result(2023)
get_referendum_result <- function(year = 2023) {
  referendum_event_id(year)
  x <- aec_referendum_result_2023
  formal <- x$yes_votes + x$no_votes
  df <- data.frame(
    state = x$state,
    yes_votes = x$yes_votes,
    yes_pct = round(100 * x$yes_votes / formal, 2),
    no_votes = x$no_votes,
    no_pct = round(100 * x$no_votes / formal, 2),
    informal_votes = x$informal_votes,
    total_votes = formal + x$informal_votes,
    year = year,
    stringsAsFactors = FALSE
  )
  class(df) <- c("tbl_df", "tbl", "data.frame")
  df
}

#' Get referendum results by polling place
#'
#' Votes for Yes and No at every polling place.
#'
#' @section Which votes are included:
#' The AEC's polling place files hold ordinary votes only: those cast in person
#' for the voter's own division, on the day or at an early voting centre. Postal,
#' absent, provisional and other declaration votes are left out, so rows here do
#' not add up to the result. For New South Wales they hold 1,694,477 of the
#' 2,058,764 votes for Yes. The final result is in [get_referendum_result()].
#'
#' @param year Referendum year. See [list_referendums()].
#' @inheritParams get_fp_by_booth
#' @return A tibble with one row per polling place: `state`, `division_id`,
#'   `division`, `pollingplaceid`, `pollingplace`, `questionno`, `yesvotes`,
#'   `yespercentage`, `novotes`, `nopercentage`, `formalvotes`,
#'   `formalpercentage`, `informalvotes`, `informalpercentage`, `total_votes`
#'   and `year`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_referendum_by_booth(2023, state = "TAS")
#' })
#' options(op)
#' }
get_referendum_by_booth <- function(year = 2023, state = NULL, refresh = FALSE) {
  df <- aec_by_state(
    referendum_event_id(year), "ReferendumPollingPlaceResultsByState", state, refresh,
    needs = c("state", "division_id", "division", "pollingplaceid", "pollingplace",
              "yesvotes", "novotes", "formalvotes", "informalvotes")
  )
  df$year <- year
  df
}

#' Get referendum turnout
#'
#' How many people were enrolled and how many voted, with every type of vote
#' included.
#'
#' @inheritParams get_referendum_by_booth
#' @param by `"division"` (the default) or `"state"`.
#' @return A tibble with one row per division, or per state and territory:
#'   `enrolment`, `turnout` (people who voted), `turnoutpercentage` and `year`,
#'   after `division_id`, `division` and `state`, or `state` and its full name,
#'   `statenm`.
#' @export
#' @examples
#' \donttest{
#' op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
#' try({
#'   get_referendum_turnout(2023, by = "state")
#' })
#' options(op)
#' }
get_referendum_turnout <- function(year = 2023, by = "division", refresh = FALSE) {
  event_id <- referendum_event_id(year)
  by <- aec_choice(by, c("division", "state"), "by")
  file <- if (by == "state") "ReferendumTurnoutByState" else "ReferendumTurnoutByDivision"
  df <- aec_fetch(event_id, file, refresh, needs = c(
    "state", if (by == "division") c("division", "division_id"), "enrolment", "turnout"
  ))
  df$year <- year
  df
}
