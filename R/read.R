# Reading the AEC's CSV files into tables with the same columns whatever the
# file and the year.

# The AEC's names for columns, and the one name each has in every table here.
# The others keep the AEC's name in lower case.
AEC_NAMES <- c(
  divisionid = "division_id",
  divisionnm = "division",
  stateab = "state",
  partyab = "party",
  partynm = "party_name",
  givennm = "given_name",
  pollingplacenm = "pollingplace",
  totalvotes = "total_votes",
  `australian labor party votes` = "alp_votes",
  `australian labor party percentage` = "alp_pct",
  `liberal/national coalition votes` = "lnp_votes",
  `liberal/national coalition percentage` = "lnp_pct"
)

# Columns that hold numbers. Everything else is text: a postcode such as 0800
# must not become 800.
AEC_NUMBERS <- c(
  "division_id", "candidateid", "pollingplaceid", "pollingplacetypeid",
  "ballotposition", "ordinaryvotes", "absentvotes", "provisionalvotes",
  "prepollvotes", "postalvotes", "total_votes", "swing",
  "alp_votes", "alp_pct", "lnp_votes", "lnp_pct",
  "enrolment", "turnout", "turnoutpercentage", "turnoutswing",
  "latitude", "longitude"
)

# One AEC file as a tibble with the columns asked for, by the names above, in
# the order they have in the file. A column that is not there is an error. One
# that the AEC has added is left out.
aec_read <- function(path, columns) {
  file <- basename(path)
  # The first line describes the file ("2025 Federal Election ... [Event:31496
  # Phase:FinalResults ...]") and the second has the column names
  top <- readLines(path, n = 1L, warn = FALSE)
  skip <- if (grepl(AEC_HEADINGS, top, ignore.case = TRUE, useBytes = TRUE)) 0L else 1L
  df <- suppressWarnings(readr::read_csv(
    path, skip = skip, na = "", progress = FALSE, show_col_types = FALSE,
    col_types = readr::cols(.default = readr::col_character())
  ), classes = "vroom_parse_issue")
  bad <- nrow(readr::problems(df))
  if (bad > 0L) {
    aec_abort(c(
      "The saved copy of {file} is damaged: {bad} row{?s} {?has/have} the wrong number of columns.",
      "i" = "Use {.code refresh = TRUE} to download it again."
    ), "readaec_layout_error")
  }

  names(df) <- tolower(names(df))
  known <- match(names(df), names(AEC_NAMES))
  names(df)[!is.na(known)] <- AEC_NAMES[known[!is.na(known)]]
  # The 2004 files have one mark, headed "SittingMemberFl". It is on the 150
  # members and 40 senators who were elected, not on those who held the seats
  # before
  if ("sittingmemberfl" %in% names(df)) {
    df$elected <- ifelse(df$sittingmemberfl %in% "#", "Y", "N")
    df$historicelected <- NA_character_
  }
  missing <- setdiff(columns, names(df))
  if (length(missing)) {
    aec_abort(c(
      "{file} does not have the column{?s} {.val {missing}}.",
      "i" = "The AEC has probably changed the file. Please report it at {.url {AEC_ISSUES}}."
    ), "readaec_layout_error")
  }
  df <- df[names(df) %in% columns]

  for (col in intersect(names(df), AEC_NUMBERS)) {
    x <- suppressWarnings(as.numeric(df[[col]]))
    lost <- sum(is.na(x) & !is.na(df[[col]]))
    if (lost > 0L) {
      cli::cli_warn("{lost} value{?s} of {.field {col}} in {file} {?is not a number/are not numbers} and {?is/are} missing.")
    }
    df[[col]] <- x
  }
  aec_tibble(df)
}

aec_tibble <- function(df) {
  attr(df, "spec") <- NULL
  attr(df, "problems") <- NULL
  class(df) <- c("tbl_df", "tbl", "data.frame")
  df
}

# One of the AEC's files for an election, downloaded if need be. The largest
# come split by state.
aec_table <- function(event_id, file, columns, refresh = FALSE, state = NULL) {
  name <- paste(c(paste0(file, "Download"), event_id, state), collapse = "-")
  aec_one_party(aec_read(aec_download(event_id, name, refresh), columns), event_id)
}

# A finished table: the columns in order, and the year.
aec_finish <- function(df, columns, year) {
  df <- df[columns]
  df$year <- as.numeric(year)
  df
}

# The AEC's candidate files give some parties a code that its files of votes do
# not use. The Greens are GRN in every state there, but GVIC in Victoria here,
# so adding up GRN would leave Victoria out. Use the code from the files of votes
# throughout. NA in `event_id` is every election. The same files leave the code
# of a candidate with no party blank, where the files of votes have NAFD.
#
# Three parties change code from one election to another, in all the files: One
# Nation was HAN in 2004 and is ON since, the Liberal National Party of Queensland
# LNQ in 2010 and LNP since, and the Australian Democrats DEM to 2013 and AUD from
# 2019. Each has one code here.
AEC_PARTY_CODES <- data.frame(
  event_id = c(NA, NA, 12246, 20499, 31496, 12246, 15508, NA),
  code = c("GVIC", "CLR", "NGS", "ARTS", "FFPA", "HAN", "LNQ", "AUD"),
  use = c("GRN", "ALP", "NGST", "TAP", "FFP", "ON", "LNP", "DEM"),
  stringsAsFactors = FALSE
)

aec_one_party <- function(df, event_id) {
  if (!"party" %in% names(df)) return(df)
  codes <- AEC_PARTY_CODES[is.na(AEC_PARTY_CODES$event_id) |
                             AEC_PARTY_CODES$event_id == event_id, ]
  hit <- match(df$party, codes$code)
  df$party[!is.na(hit)] <- codes$use[hit[!is.na(hit)]]
  if ("surname" %in% names(df)) {
    df$party[is.na(df$party) & !df$surname %in% "Informal"] <- "NAFD"
  }
  df
}

# Files of first preferences also have an "Informal" row for the ballot papers
# that were not filled in properly. `formal` tells them apart.
aec_mark_formal <- function(df) {
  df$formal <- !(df$surname %in% "Informal" & df$candidateid %in% 999)
  df
}

# The two-party files give one swing. It belongs to whichever side the AEC puts
# first in the file, which is the side that was in government: the Coalition in
# 2004, 2007 and 2016 to 2022, Labor in 2010, 2013 and 2025. Return the swing to
# Labor in every year.
#
# Where there was no earlier result (some new polling places, or a division the
# AEC gave no notional result) the file repeats the share as the swing, as if the
# share had been nought before. Those swings are missing here. So are the shares
# of polling places that took no votes, which the file gives as nought.
aec_alp_swing <- function(df) {
  labor_first <- match("alp_votes", names(df)) < match("lnp_votes", names(df))
  share <- if (labor_first) df$alp_pct else df$lnp_pct
  swing <- aec_real_swing(df$swing, share)
  empty <- df$total_votes %in% 0
  swing[empty] <- NA
  df$alp_pct[empty] <- NA
  df$lnp_pct[empty] <- NA
  df$alp_swing <- if (labor_first) swing else -swing
  df
}

# A swing of the whole share, for the side it belongs to or for the other, means that
# the share was 0 or 100 before: there was nothing to measure it from.
aec_real_swing <- function(swing, share) {
  before <- share - swing
  swing[before < 0.005 | before > 99.995] <- NA
  swing
}

# 2010 was the first election with results for each early voting centre. The AEC's
# two-party and two-candidate files measure them from the whole division's early
# votes in 2007, and in some divisions from the wrong side's share of them: Mildura,
# where Labor had 26 per cent, has a swing of -45. Its files of first preferences do not
# have the fault. There were 682 such centres, type 5 in the file of polling places: 531
# have PPVC in their name and 151 are called "Divisional Office (PREPOLL)", or in one
# case "Assistant Divisional Office (PREPOLL)". No other place has either word.
aec_early_2010 <- function(df, year) year == 2010 & grepl("PPVC|PREPOLL", df$pollingplace)

# --- Arguments ---------------------------------------------------------------

AEC_STATES <- c("NSW", "VIC", "QLD", "WA", "SA", "TAS", "ACT", "NT")

# State abbreviations as asked for, in capitals. NULL means all of them.
aec_states <- function(state) {
  if (is.null(state)) return(AEC_STATES)
  asked <- toupper(trimws(as.character(state)))
  if (!is.character(state) || !length(state) || !all(asked %in% AEC_STATES)) {
    bad <- if (is.character(state)) unique(state[!asked %in% AEC_STATES])
    aec_abort(c(
      "{.arg state} must be one or more state abbreviations, or NULL for all of them.",
      "x" = if (length(bad)) "Not {?a state/states}: {.val {bad}}.",
      "i" = "Use {.or {.val {AEC_STATES}}}."
    ), "readaec_input_error")
  }
  unique(asked)
}

# Checked before anything is downloaded, so without looking the names up.
aec_check_division <- function(division) {
  ok <- is.null(division) ||
    (is.character(division) && length(division) > 0L && !anyNA(division) &&
       all(nzchar(trimws(division))))
  if (!ok) {
    aec_abort(
      "{.arg division} must be one or more division names, such as {.val Kooyong}, or NULL for all of them.",
      "readaec_input_error"
    )
  }
}

# TRUE for the rows of the divisions asked for, by name in any case. `names` is a
# list of columns to look in: a division renamed between two elections has two
# names. `when` says which election, in words.
aec_in_divisions <- function(division, names, when) {
  held <- unique(unlist(names))
  held <- held[!is.na(held)]
  if (is.null(division)) return(rep(TRUE, length(names[[1L]])))
  asked <- tolower(trimws(division))
  none <- unique(division[!asked %in% tolower(held)])
  if (length(none)) {
    far <- utils::adist(tolower(trimws(none)), tolower(held))
    near <- held[apply(far <= 3 & far == apply(far, 1, min), 2, any)]
    aec_abort(c(
      "{.arg division} must name divisions that existed in {when}. There was none called {.or {.val {none}}}.",
      "i" = if (length(near)) "Did you mean {.or {.val {near}}}?" else
        "{.fn get_tpp} lists the divisions of each election."
    ), "readaec_input_error")
  }
  Reduce(`|`, lapply(names, function(x) tolower(x) %in% asked))
}
