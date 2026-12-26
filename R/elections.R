# Election dates and event numbers, checked against the AEC's lists of elections
# (www.aec.gov.au/elections/federal_elections/) and of results
# (results.aec.gov.au) on 26 December 2026.
aec_elections <- data.frame(
  year = c(2001, 2004, 2007, 2010, 2013, 2016, 2019, 2022, 2025),
  event_id = c(10822, 12246, 13745, 15508, 17496, 20499, 24310, 27966, 31496),
  date = as.Date(c(
    "2001-11-10", "2004-10-09", "2007-11-24", "2010-08-21",
    "2013-09-07", "2016-07-02", "2019-05-18", "2022-05-21", "2025-05-03"
  )),
  type = c(
    "general", "general", "general", "general", "general",
    "double_dissolution", "general", "general", "general"
  ),
  # The AEC has files for 2004 onwards
  has_downloads = c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),
  stringsAsFactors = FALSE
)

# The fresh election for Western Australia's senators on 5 April 2014, held
# after the 2013 result was declared void.
WA_SENATE_2014 <- 17875

#' List federal elections
#'
#' @return A data frame with one row per general election since 2001 and the
#'   columns:
#'   \item{year}{Election year, as the other functions take it.}
#'   \item{event_id}{The AEC's number for the election.}
#'   \item{date}{Polling day.}
#'   \item{type}{`"double_dissolution"` for 2016, when every senator was up for
#'     election, and `"general"` otherwise.}
#'   \item{has_downloads}{`TRUE` for the elections this package can download
#'     (2004 onwards). 2001 is listed for reference.}
#'
#'   The 2014 Western Australian Senate election is not listed, because it did
#'   not elect a House. [get_senate()] and [get_senators_elected()] take
#'   `year = 2014` for it.
#' @export
#' @examples
#' list_elections()
#'
#' # Only years with downloadable data
#' subset(list_elections(), has_downloads)
list_elections <- function() {
  aec_elections
}

# The AEC's number for the election in one year. `wa_senate` allows 2014.
year_to_event_id <- function(year, wa_senate = FALSE) {
  if (!is.numeric(year) || length(year) != 1L || is.na(year)) {
    aec_abort(c(
      "{.arg year} must be one election year, such as 2025.",
      "i" = "For several elections, call the function once for each year."
    ), "readaec_input_error")
  }
  if (wa_senate && year == 2014) return(WA_SENATE_2014)
  row <- aec_elections[aec_elections$year == year, ]
  if (!nrow(row)) {
    aec_abort("{year} is not a federal election year since 2001. See {.fn list_elections}.",
              "readaec_input_error")
  }
  if (!row$has_downloads) {
    aec_abort(
      "Results for {year} are not available as files. The files start in 2004.",
      "readaec_input_error"
    )
  }
  row$event_id
}
