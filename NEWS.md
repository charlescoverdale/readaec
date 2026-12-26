# readaec (development version)

This version changes results and the names of some columns. Read the first two
sections before updating code that uses the package.

## Results that were wrong

* The two-party swing had the wrong sign in some years. The AEC gives the swing
  to whichever side was in government, and `get_tpp()`, `get_tpp_by_booth()` and
  `get_by_election_tpp()` passed it on as if it always meant the same thing. The
  column is now `alp_swing`, the swing to Labor, in every year. `swing` was the
  swing to the Coalition in 2007, 2016, 2019 and 2022 and to Labor in 2010, 2013
  and 2025.

* `get_swing()` matched divisions by the AEC's number for them, which can change
  when the name does. Prospect and McMahon in 2010, six renamed divisions in 2019
  (such as Batman and Cooper) and Corangamite in 2022 came back as two rows with
  no swing, one of them without a name. In 2010 Reid, and in 2016 Hunter, were
  compared with a different division of the same name. Divisions are now followed
  through every change of name since 2004.

* `get_swing()` said that too many seats had changed hands: 31 in 2010, when the AEC
  lists 18, and 43 in 2013, when it lists 22. Most were in Queensland, where the AEC's
  code for the merged Liberal National Party was new in 2010 and changed in 2013.
  For elections in a row, the seats now match the AEC's own list at every election
  since 2007, apart from Kennedy in 2013.

* `get_swing()` compared votes across new boundaries without saying so. It now
  returns the AEC's own swing, which allows for them, as `aec_alp_swing`, and
  `redistribution_flag` is `TRUE` wherever the two differ by more than 0.1
  points. Before, it marked only divisions that were new or abolished.

* A new polling place, or a division with no earlier result, had its whole vote
  as its swing, such as 57 points in Whitlam in 2019. Those are missing now, as
  are the shares of polling places where nobody voted, which were 0.

* Giving a filter two values, such as `state = c("VIC", "NSW")` in
  `get_swing()`, dropped about half of the rows that should have been kept.

* The Greens in Victoria had the code `GVIC` in `get_candidates()`, `get_dop()`
  and `get_senators_elected()` and `GRN` in the tables of votes. Country Labor and
  three small parties also had two codes. Each party has one code now.

* `get_senate(2013)` and `get_senators_elected(2013)` return the result for
  Western Australia that was declared void in February 2014. They still do,
  because the AEC's files do, but they now say so. Use `year = 2014` for the
  election that replaced it.

* A few polling places had the coordinates 0, 0, which is in the Atlantic. They
  are missing now.

## Columns that have new names

Every table now uses the same names for the same things. The division tables,
such as `get_fp()` and `get_tpp()`, already used most of these. The polling
place, by-election, candidate, member, Senate, enrolment and turnout tables used
the AEC's own.

| Before | Now |
|---|---|
| `divisionnm` | `division` |
| `divisionid` | `division_id` |
| `stateab` | `state` |
| `partyab` | `party` |
| `partynm`, `partyname` | `party_name` |
| `givennm` | `given_name` |
| `pollingplacenm` | `pollingplace` |
| `ticket` (Senate, up to 2019) | `group` |
| `totalvotes` | `total_votes` |
| `australian labor party votes` and `percentage` | `alp_votes`, `alp_pct` |
| `liberal/national coalition votes` and `percentage` | `lnp_votes`, `lnp_pct` |
| `swing` (two-party tables only) | `alp_swing` |

Tables of first preferences have a new column, `formal`, which is `FALSE` on the
rows for informal votes. Those rows were always there, and counting them as a
candidate gives the wrong shares.

## New

* `get_by_election_result()` gives the official result of all 24 by-elections since
  2008, with every type of vote. The AEC's files, and so the other by-election
  functions, leave out postal and other declaration votes: more than a quarter of
  the vote in Gippsland in 2008. The help pages did not say so.

* `get_referendum_result()` gives the official result of the 2023 referendum by
  state. `get_referendum_by_booth()` holds only the votes cast at polling places.

* The 2004 election. The package said that the AEC had no files for it. It does,
  in another folder.

* The 2014 Western Australian Senate election, with `year = 2014` in
  `get_senate()`, `get_senators_elected()` and
  `get_candidates(chamber = "senate")`.

* `options(readaec.base_url = )` reads from a copy of the AEC's site. When its own
  is offline, the Internet Archive has most of the files. See `?readaec`.

* `get_fp_by_booth()`, `get_referendum_by_booth()` and `get_swing()` take several
  states, and `get_polling_places()` and `get_swing()` several divisions, in
  capitals or not.

## Other fixes

* When the AEC cannot be reached, a saved copy that is past its time limit is used
  and its date is given. Before, it was an error. Error messages now say whether
  there is no such file, the AEC refused, its site is offline, or the connection
  failed.

* Downloads now stop with a clear message when the AEC sends a web page in
  place of a results file. When its results site is offline the AEC redirects
  every file to its home page, and readaec saved that page as the CSV: calls
  failed with "Can't rename columns that don't exist" or returned a
  meaningless table, and kept doing so from the cache for up to 30 days after
  the site came back. Web pages are no longer cached, and any already in the
  cache are downloaded again.

* A download that is interrupted no longer replaces a good saved copy.

* A column that the AEC removes or renames is an error that names it, not a table
  without it.

* `clear_cache()` deletes only files that readaec downloaded. If you had
  pointed `options(readaec.cache_dir = )` at a folder that held your own
  work, it deleted every file in it. The default cache folder was never
  affected.

* A year or division that is missing, is text, or is several values at once is
  refused with a message that says what is wanted.

* Examples that download data no longer raise an error when the AEC is
  unreachable.

* The help for `get_senate()` now says how to add up a group's votes, and that a
  joint ticket's rows have more than one party name.

* The README said that eechidna is on CRAN and that The Tally Room is a source of
  federal results. Neither was right. It is corrected.

* The package no longer needs dplyr or glue.

# readaec 0.2.1

* Downloads now time out instead of hanging. httr2 sets no transfer timeout,
  so an AEC server that accepted the connection and then stalled would hang
  the R session indefinitely (and on CRAN, the whole check). Requests now
  abort after 20 seconds without a connection, or 60 seconds of a stalled
  transfer, and the failure is reported with the file name and URL. Slow but
  progressing downloads still finish.

* The download cache now expires. Cached files were reused forever, so a
  user who first downloaded a file while the AEC was still counting, or
  before the AEC revised it, kept the stale copy until they called
  `clear_cache()` or passed `refresh = TRUE`. Files older than 30 days are
  now downloaded again; set `options(readaec.cache_ttl = )` in hours to
  change this.

# readaec 0.2.0

## New data

* By-election support: `list_by_elections()` plus `get_by_election_fp()`,
  `get_by_election_tcp()`, `get_by_election_tpp()`, and
  `get_by_election_candidates()`. Covers all 24 House by-elections with AEC
  CSV downloads, from Gippsland 2008 to Farrer 2026.
* Referendum support: `list_referendums()`, `get_referendum_by_booth()`, and
  `get_referendum_turnout()` for the 2023 Voice referendum, including
  booth-level Yes/No counts.
* `get_dop()` returns the full count-by-count distribution of preferences by
  division, the dataset needed to analyse seats won from behind on
  preference flows.
* `get_tcp_by_booth()` returns two-candidate preferred votes by polling
  place.
* `get_senators_elected()` returns senators elected in order of election.

## Improvements and fixes

* `get_swing()` now reports the party that actually won each seat
  (`winner_from`, `winner_to`), joined from the AEC members elected file.
  Previously winners were inferred from TPP shares, which misidentified
  seats won by independents and minor parties. The TPP-based columns are
  retained as `tpp_leader_from` and `tpp_leader_to`.
* All data functions gain a `refresh` argument to force a re-download,
  useful on election night when cached counts go stale.
* HTTP failures now produce a readable error with the status code.
  Previously the status check was unreachable because 'httr2' errors on
  non-200 responses before the check ran.
* Downloads are written to a temporary file and only moved into the cache
  once complete, so an interrupted download can no longer leave a corrupt
  file that is served from cache indefinitely.
* Requests now identify the package via a user agent and retry up to three
  times on transient failures.
* Column types are now guessed from the whole file rather than the first
  1000 rows, fixing parsing warnings on `get_polling_places()`.

# readaec 0.1.3 (not released)

* Added HTTP status validation to `get_fp_by_booth()` for consistency with
  other data functions.

# readaec 0.1.2

* Examples now cache to `tempdir()` instead of the user's home directory,
  fixing CRAN policy compliance for `\donttest` examples.
* Cache directory is now configurable via `options(readaec.cache_dir = ...)`.
* Replaced `rappdirs` dependency with `tools::R_user_dir()` (base R).

# readaec 0.1.1

* Added AEC web service URL to DESCRIPTION per CRAN policy
* Added `\value` documentation to `clear_cache()`
* Changed `\dontrun{}` to `\donttest{}` in all examples that require a network connection

# readaec 0.1.0

* Initial CRAN release.
* Functions for accessing House of Representatives data: `get_fp()`, `get_tpp()`, `get_tcp()`, `get_members_elected()`.
* Booth-level functions: `get_fp_by_booth()`, `get_tpp_by_booth()`.
* Senate data: `get_senate()`.
* Candidate and enrolment data: `get_candidates()`, `get_enrolment()`, `get_turnout()`, `get_polling_places()`.
* Cross-election swing analysis: `get_swing()`.
* Local caching via `rappdirs` with `clear_cache()`.
* Data available for federal elections 2007–2025.
