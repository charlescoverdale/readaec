# Builds the table behind get_by_election_result() from the AEC's results pages.
#
# The AEC's downloadable files for by-elections leave out postal and other
# declaration votes. The full result is only on its web pages, so it is copied
# from there. Run from the top of the package:
#
#   Rscript data-raw/by_election_results.R <folder>
#
# Pages already in <folder> are used as they are. Others are downloaded to it,
# from the AEC or, with READAEC_BASE_URL set, from a copy of its site such as
# https://web.archive.org/web/2026id_/https://results.aec.gov.au. The table was
# last built on 26 December 2026 from the Internet Archive's copies, because the
# AEC's results site was offline.

library(xml2)
pkgload::load_all(".", quiet = TRUE)

folder <- commandArgs(TRUE)[1]
stopifnot(!is.na(folder))
dir.create(folder, showWarnings = FALSE, recursive = TRUE)
base <- Sys.getenv("READAEC_BASE_URL", "https://results.aec.gov.au")

# The AEC's number for each division at the time, which is in the page's address
division_ids <- c(
  `31633` = 118, `29807` = 112, `29778` = 210, `29422` = 159, `28791` = 197,
  `25881` = 164, `25820` = 117, `22844` = 152, `22696` = 245, `22695` = 188,
  `22694` = 302, `22693` = 240, `22692` = 193, `21751` = 199, `21379` = 105,
  `21364` = 135, `19402` = 137, `18126` = 236, `17552` = 163, `14357` = 108,
  `14358` = 215, `13827` = 130, `13826` = 188, `13813` = 213
)

# From December 2017 one page has everything. Before that the votes by type have
# a page of their own.
page_name <- function(event_id) {
  kind <- if (event_id >= 21364) "HouseDivisionPage" else "HouseDivisionFirstPrefsByVoteType"
  sprintf("%s-%d-%d.htm", kind, event_id, division_ids[[as.character(event_id)]])
}

read_page <- function(event_id) {
  name <- page_name(event_id)
  # Allow for files saved with the whole address as their name
  path <- list.files(folder, full.names = TRUE)
  path <- path[endsWith(path, name)]
  if (!length(path)) {
    path <- file.path(folder, name)
    utils::download.file(sprintf("%s/%d/Website/%s", base, event_id, name), path, mode = "wb")
    Sys.sleep(10)
  }
  read_html(path[1])
}

cells <- function(row) {
  trimws(gsub("[[:space:]\u00a0]+", " ", xml_text(xml_find_all(row, "./td|./th"))))
}

# A table of votes by type. Each type has two columns, votes and share.
vote_table <- function(table) {
  rows <- lapply(xml_find_all(table, ".//tr"), cells)
  head <- rows[[1]]
  stopifnot(
    identical(head[c(1:5, 7:8)],
              c("Candidate", "Party", "Ordinary", "Absent", "Provisional", "Postal", "Total")),
    tolower(head[6]) %in% c("pre-poll", "early vote (pre-poll)", "declaration pre-poll")
  )
  rows <- rows[lengths(rows) >= 14]
  number <- function(i) as.numeric(gsub(",", "", vapply(rows, `[[`, "", i)))
  data.frame(
    name = vapply(rows, `[[`, "", 1), party_name = vapply(rows, `[[`, "", 2),
    ordinaryvotes = number(3), absentvotes = number(5), provisionalvotes = number(7),
    prepollvotes = number(9), postalvotes = number(11), total_votes = number(13),
    status = vapply(rows, function(r) if (length(r) >= 15) r[15] else "", ""),
    stringsAsFactors = FALSE
  )
}

one <- function(event_id) {
  page <- read_page(event_id)
  tables <- xml_find_all(page, ".//table[not(.//table)]")
  is_votes <- vapply(tables, function(t) {
    first <- cells(xml_find_first(t, ".//tr"))
    length(first) >= 8 && identical(first[3], "Ordinary")
  }, NA)
  stopifnot(sum(is_votes) == 2)
  fp <- vote_table(tables[is_votes][[1]])
  tcp <- vote_table(tables[is_votes][[2]])
  tcp <- tcp[!tolower(tcp$name) %in% c("formal", "informal", "total"), ]

  sums <- fp[tolower(fp$name) %in% c("formal", "informal", "total"), ]
  votes <- c("ordinaryvotes", "absentvotes", "provisionalvotes", "prepollvotes",
             "postalvotes", "total_votes")
  people <- fp[!tolower(fp$name) %in% c("formal", "informal", "total"), ]
  formal <- sums[tolower(sums$name) == "formal", ]
  informal <- sums[tolower(sums$name) == "informal", ]

  # The page's own totals
  stopifnot(
    nrow(tcp) == 2, nrow(formal) == 1, nrow(informal) == 1,
    colSums(people[votes]) == unlist(formal[votes]),
    rowSums(people[votes[1:5]]) == people$total_votes,
    sum(tcp$total_votes) == formal$total_votes,
    tcp$name %in% people$name
  )
  winner <- tcp$name[which.max(tcp$total_votes)]
  if (any(nzchar(people$status))) stopifnot(identical(people$name[people$status == "Elected"], winner))

  informal$name <- "Informal, Informal"
  informal$party_name <- NA
  all <- rbind(people, informal)
  out <- data.frame(
    event_id = event_id,
    surname = sub(", .*$", "", all$name),
    given_name = sub("^[^,]*, ", "", all$name),
    party_name = all$party_name,
    elected = ifelse(all$name == winner, "Y", "N"),
    all[votes],
    tcp_votes = tcp$total_votes[match(all$name, tcp$name)],
    formal = c(rep(TRUE, nrow(people)), FALSE),
    stringsAsFactors = FALSE
  )
  out$party_name[!nzchar(out$party_name)] <- NA
  out
}

ids <- aec_by_elections$event_id[aec_by_elections$has_downloads]
stopifnot(setequal(ids, names(division_ids)))
aec_by_election_results <- do.call(rbind, lapply(ids, one))
row.names(aec_by_election_results) <- NULL

save(aec_by_election_results, file = "R/sysdata.rda", version = 2, compress = "xz")
message(nrow(aec_by_election_results), " rows for ", length(ids), " by-elections")
