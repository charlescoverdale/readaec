# Reading the AEC's CSV files into tables with the same column names whatever
# the file and the year.

# The AEC writes the same thing under several names: `DivisionNm` in most files
# and `DivisionName` in the referendum's, `Ticket` up to 2019 and `Group` after.
# Each gets one name here. All other columns keep the AEC's name in lower case.
AEC_NAMES <- c(
  divisionid = "division_id",
  divisionnm = "division",
  divisionname = "division",
  stateab = "state",
  partyab = "party",
  partynm = "party_name",
  partyname = "party_name",
  givennm = "given_name",
  pollingplacenm = "pollingplace",
  ticket = "group",
  electedorder = "elected_order",
  totalvotes = "total_votes",
  `australian labor party votes` = "alp_votes",
  `australian labor party percentage` = "alp_pct",
  `liberal/national coalition votes` = "lnp_votes",
  `liberal/national coalition percentage` = "lnp_pct"
)

# Columns that hold numbers. Everything else is text: a postcode such as 0800
# and a Senate group called T or F must not be turned into something else.
AEC_NUMBERS <- c(
  "division_id", "candidateid", "pollingplaceid", "pollingplacetypeid",
  "ballotposition", "countnumber", "calculationvalue", "elected_order",
  "ordinaryvotes", "absentvotes", "provisionalvotes", "prepollvotes",
  "postalvotes", "total_votes", "swing",
  "alp_votes", "alp_pct", "lnp_votes", "lnp_pct",
  "closeofrollsenrolment", "notebookrolladditions", "notebookrolldeletions",
  "reinstatementspostal", "reinstatementsprepoll", "reinstatementsabsent",
  "reinstatementsprovisional", "enrolment",
  "turnout", "turnoutpercentage", "turnoutswing", "totalpercentage",
  "latitude", "longitude",
  "questionno", "yesvotes", "yespercentage", "novotes", "nopercentage",
  "formalvotes", "formalpercentage", "informalvotes", "informalpercentage"
)

# One AEC file as a tibble. `needs` are columns the caller relies on, by the
# names in AEC_NAMES.
aec_read <- function(path, needs = character()) {
  file <- basename(path)
  # The first line describes the file ("2025 Federal Election ... [Event:31496
  # Phase:FinalResults ...]") and the second has the column names
  top <- readLines(path, n = 1L, warn = FALSE)
  has_names <- grepl("(^|,)\"?(StateAb|DivisionID)\"?(,|$)", top, ignore.case = TRUE)
  skip <- if (any(has_names)) 0L else 1L
  df <- readr::read_csv(
    path, skip = skip, na = "", progress = FALSE, show_col_types = FALSE,
    col_types = readr::cols(.default = readr::col_character())
  )
  bad <- nrow(readr::problems(df))
  if (bad > 0L) {
    cli::cli_warn("{bad} row{?s} of {file} do{?es/} not have the expected number of columns.")
  }

  names(df) <- tolower(names(df))
  known <- match(names(df), names(AEC_NAMES))
  names(df)[!is.na(known)] <- AEC_NAMES[known[!is.na(known)]]
  # The 2004 files have one mark, headed "SittingMemberFl". It is on the 150
  # members and 40 senators who were elected, not on those who held the seats
  # before
  if ("sittingmemberfl" %in% names(df)) {
    i <- which(names(df) == "sittingmemberfl")
    df <- cbind(
      df[seq_len(i - 1L)],
      elected = ifelse(df$sittingmemberfl %in% "#", "Y", "N"),
      historicelected = rep(NA_character_, nrow(df)),
      df[-seq_len(i)]
    )
  }
  missing <- setdiff(needs, names(df))
  if (length(missing)) {
    aec_abort(c(
      "{file} does not have the column{?s} {.val {missing}}.",
      "i" = "The AEC has probably changed the file. Please report it at {.url https://github.com/charlescoverdale/readaec/issues}."
    ), "readaec_layout_error")
  }

  for (col in intersect(names(df), AEC_NUMBERS)) {
    x <- suppressWarnings(as.numeric(df[[col]]))
    lost <- sum(is.na(x) & !is.na(df[[col]]))
    if (lost > 0L) {
      cli::cli_warn("{lost} value{?s} of {.field {col}} in {file} {?is/are} not {?a number/numbers} and {?is/are} missing.")
    }
    df[[col]] <- x
  }
  attr(df, "spec") <- NULL
  attr(df, "problems") <- NULL
  class(df) <- c("tbl_df", "tbl", "data.frame")
  df
}

# One of the AEC's files for an event, downloaded if need be. Large files come
# split by state.
aec_fetch <- function(event_id, file, refresh = FALSE, state = NULL, needs = character()) {
  name <- paste(c(paste0(file, "Download"), event_id, state), collapse = "-")
  aec_one_party(aec_read(aec_download(event_id, name, refresh), needs), event_id)
}

# The AEC's candidate, preference and Senate files give some parties a code that
# its files of votes do not use. The Greens are GRN in every state there, but
# GVIC in Victoria here, so adding up GRN would leave Victoria out. Use the code
# from the files of votes throughout. NA in `event_id` is every election. The
# same files leave the code of a candidate with no party blank, where the files of
# votes have NAFD.
AEC_PARTY_CODES <- data.frame(
  event_id = c(NA, NA, 12246, 20499, 31496),
  code = c("GVIC", "CLR", "NGS", "ARTS", "FFPA"),
  use = c("GRN", "ALP", "NGST", "TAP", "FFP"),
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

# Files with a row per candidate also have an "Informal" row for the ballot
# papers that were not filled in properly. `formal` tells them apart.
aec_mark_formal <- function(df) {
  df$formal <- !(df$surname %in% "Informal" & df$candidateid %in% 999)
  df
}

# The two-party files give one swing. It belongs to whichever side the AEC puts
# first in the file, which is the side that was in government: the Coalition in
# 2004, 2007 and 2016 to 2022, Labor in 2010, 2013 and 2025. Return the swing to Labor
# in every year.
#
# Where there was no earlier result (a new polling place, or a division the AEC
# gave no notional result) the file repeats the share as the swing, as if the
# share had been nought before. Those swings are missing here. So are the shares
# of polling places that took no votes, which the file gives as nought.
aec_alp_swing <- function(df) {
  labor_first <- match("alp_votes", names(df)) < match("lnp_votes", names(df))
  share <- if (labor_first) df$alp_pct else df$lnp_pct
  swing <- df$swing
  swing[abs(swing - share) < 0.005] <- NA
  empty <- df$total_votes %in% 0
  swing[empty] <- NA
  df$alp_pct[empty] <- NA
  df$lnp_pct[empty] <- NA
  df$swing <- if (labor_first) swing else -swing
  names(df)[names(df) == "swing"] <- "alp_swing"

  shares <- c("alp_votes", "alp_pct", "lnp_votes", "lnp_pct", "total_votes", "alp_swing")
  df[c(setdiff(names(df), shares), shares)]
}

AEC_TPP_COLUMNS <- c("alp_votes", "alp_pct", "lnp_votes", "lnp_pct", "total_votes", "swing")

# --- Arguments ---------------------------------------------------------------

AEC_STATES <- c("NSW", "VIC", "QLD", "WA", "SA", "TAS", "ACT", "NT")

# State abbreviations in the AEC's order. NULL means all of them.
aec_states <- function(state) {
  if (is.null(state)) return(AEC_STATES)
  asked <- toupper(trimws(as.character(state)))
  bad <- unique(state[!asked %in% AEC_STATES])
  if (length(bad) || !length(asked)) {
    aec_abort(c(
      if (length(bad)) "{.val {as.character(bad)}} {?is/are} not {?a state abbreviation/state abbreviations}." else "{.arg state} is empty.",
      "i" = "Use {.or {.val {AEC_STATES}}}, or NULL for all of them."
    ), "readaec_input_error")
  }
  unique(asked)
}

# One of a few words, in any case.
aec_choice <- function(x, choices, arg) {
  ok <- is.character(x) && length(x) == 1L && tolower(trimws(x)) %in% choices
  if (!ok) aec_abort("{.arg {arg}} must be {.or {.val {choices}}}.", "readaec_input_error")
  tolower(trimws(x))
}

# Keep rows for the divisions asked for, by name in any case. `names` is a list
# of columns to look in: a division renamed between two elections has two names.
aec_keep_divisions <- function(df, division, names, where) {
  if (is.null(division)) return(df)
  if (!is.character(division) || !length(division) || anyNA(division)) {
    aec_abort("{.arg division} must be one or more division names.", "readaec_input_error")
  }
  asked <- tolower(trimws(division))
  hits <- lapply(names, function(x) tolower(x) %in% asked)
  found <- unlist(lapply(names, tolower))
  none <- unique(division[!asked %in% found])
  if (length(none)) {
    cli::cli_warn("There is no division called {.val {none}} in {where}.",
                  class = "readaec_no_division")
  }
  df[Reduce(`|`, hits), ]
}
