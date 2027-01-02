# Changelog

## readaec (development version)

This version removes functions, changes results and renames some
columns. Read the first four sections before updating code that uses the
package.

### One code where the AEC changed it

The AEC changed the code of three parties between elections, and the
package now uses one throughout. One Nation is `"ON"` in 2004 too (it
was `"HAN"`), Queensland’s Liberal National Party is `"LNP"` in 2010 too
(it was `"LNQ"`), and the Australian Democrats are `"DEM"` from 2019 too
(they were `"AUD"`). Adding up a party over the years left those
elections out. A party that took a new name can still have two codes:
the Liberal Democrats are `"LDP"` to 2022 and the Libertarians `"LTP"`
in 2025.

### Cut to thirteen functions

Version 0.2.1 had 25 functions. The package now does one thing: results
of federal elections for the House of Representatives, by seat and by
polling place. Fewer functions can be checked more thoroughly and kept
working when the AEC changes its files.

| Removed | Use instead |
|----|----|
| `get_enrolment()` | [`get_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_turnout.md), whose `enrolment` column is the final roll |
| `get_dop()` | The [scrutineer](https://github.com/charlescoverdale/scrutineer) package, which includes the full counts for 2016 to 2025 |
| `get_senate()`, `get_senators_elected()` | The Senate files on the AEC’s [results site](https://results.aec.gov.au). `get_candidates(chamber = "senate")` still says who stood and who won |
| `list_by_elections()` and the four `get_by_election_` functions | The results page of the by-election on the AEC’s site, which has every type of vote |
| `list_referendums()`, `get_referendum_by_booth()`, `get_referendum_turnout()` | The 2023 referendum’s pages on the AEC’s site |

The Richmond article is gone too, because it was built on `get_dop()`.

### If you used a removed function

These faults are in version 0.2.1:

- By-election and referendum tables by polling place leave out postal
  and other declaration votes, and the help did not say so. The
  referendum table adds up to 5,017,444 Yes votes, and the official
  result was 6,286,894.
- `get_by_election_tpp()` gives a swing that is to Labor at some
  by-elections and to the Coalition at others, without saying which.
- `get_dop()` and `get_senators_elected()` give the Greens in Victoria
  the code `GVIC`, so adding up `GRN` leaves them out.
- `get_senate(2013)` and `get_senators_elected(2013)` include the
  Western Australian result that was declared void in February 2014.
- `get_senate()` splits a joint ticket between two party names. Add up
  its rows by `stateab` and `group` (`ticket` up to 2019), not by party.

### Results that were wrong

- The two-party swing had the wrong sign in some years. The AEC gives
  the swing to whichever side was in government, and
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md)
  and
  [`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md)
  passed it on as if it always meant the same thing. The column is now
  `alp_swing`, the swing to Labor, in every year. `swing` was the swing
  to the Coalition in 2007, 2016, 2019 and 2022 and to Labor in 2010,
  2013 and 2025.

- [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  matched divisions by the AEC’s number for them, which can change when
  the name does. Prospect and McMahon in 2010, six renamed divisions in
  2019 (such as Batman and Cooper) and Corangamite in 2022 came back as
  two rows with no swing, one of them without a name. In 2010 Reid, and
  in 2016 Hunter, were compared with a different division of the same
  name. Divisions are now followed through every change of name since
  2004.

- [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  said that too many seats had changed hands: 31 in 2010, when the AEC
  lists 18, and 43 in 2013, when it lists 22. Most were in Queensland,
  where the AEC’s code for the merged Liberal National Party was new in
  2010 and changed in 2013. For elections in a row, the seats now match
  the AEC’s own list at every election since 2007, apart from Kennedy in
  2013.

- [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  compared votes across new boundaries without saying so. It now returns
  the AEC’s own swing, which allows for them, as `aec_alp_swing`, and
  `redistribution_flag` is `TRUE` wherever the two differ by more than
  0.1 points. Before, it marked only divisions that were new or
  abolished.

- Some new polling places, and divisions with no earlier result, had
  their whole vote as their swing, such as 39 points in Whitlam in 2019.
  Those are missing now, as are the shares of polling places where
  nobody voted, which were 0.

- The 682 early voting centres of 2010 have no swing in
  [`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md)
  and
  [`get_tcp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tcp_by_booth.md).
  It was the first election with a result for each. The AEC’s files
  measure them from the early votes of the whole division in 2007 and,
  in some divisions, from the wrong side’s share: Mildura had a swing of
  45 points against Labor. The help also says that most new polling
  places do have a swing, from a share that the AEC does not explain.

- Giving two states, such as `state = c("VIC", "NSW")` in
  [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md),
  dropped about half of the rows that should have been kept.

- The Greens in Victoria had the code `GVIC` in
  [`get_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_candidates.md)
  and `GRN` in the tables of votes. Country Labor and three small
  parties also had two codes. Each party has one code now.

- A few polling places had the coordinates 0, 0, which is in the
  Atlantic. They are missing now.

### Columns that have new names

Every table now uses the same names for the same things. The division
tables, such as
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md)
and
[`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md),
already used most of these. The polling place, candidate, member and
turnout tables used the AEC’s own.

| Before | Now |
|----|----|
| `divisionnm` | `division` |
| `divisionid` | `division_id` |
| `stateab` | `state` |
| `partyab` | `party` ([`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md) has both) |
| `partynm` | `party_name` |
| `givennm` | `given_name` |
| `pollingplacenm` | `pollingplace` |
| `totalvotes` | `total_votes` |
| `australian labor party votes` and `percentage` | `alp_votes`, `alp_pct` |
| `liberal/national coalition votes` and `percentage` | `lnp_votes`, `lnp_pct` |
| `swing` (two-party tables only) | `alp_swing` |

Tables of first preferences have a new column, `formal`, which is
`FALSE` on the rows for informal votes. Those rows were always there,
and counting them as a candidate gives the wrong shares.

### New

- The 2004 election. The package said that the AEC had no files for it.
  It does, in another folder.

- `options(readaec.base_url = )` reads from a copy of the AEC’s site.
  When its own is offline, the Internet Archive has most of the files.
  The error message gives the line to run.

- [`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md)
  and
  [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  take several states, and
  [`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md)
  and
  [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  several divisions, in capitals or not.

- `get_candidates(2014, chamber = "senate")` gives the election that
  replaced Western Australia’s void Senate result of 2013.

### Two columns that are not what the help said

- `turnoutswing` in
  [`get_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_turnout.md)
  is not the change in turnout where boundaries have moved. The AEC
  measures it from an estimate that was too low in four states and
  territories in 2025, so 64 of 149 seats are more than a point out. The
  help now says to compare `turnoutpercentage` at the two elections.

- `historicelected` is `"Y"` for a member who stood in another seat too.
  The help said that it marks the member for that seat.

### Other fixes

- A division that did not exist at the election is an error that
  suggests the nearest name. Before, it gave a table with no rows. A
  year, state or other argument that will not do is refused with a
  message that says what is wanted.

- Downloads now stop with a clear message when the AEC sends a web page
  in place of a results file. When its results site is offline the AEC
  redirects every file to its home page, and readaec saved that page as
  the CSV: calls failed with “Can’t rename columns that don’t exist” or
  returned a meaningless table, and kept doing so from the saved copy
  for up to 30 days after the site came back. Web pages are no longer
  saved, and any already saved are downloaded again. Files that are
  empty, cut short or not one of the AEC’s tables are refused too.

- When the AEC cannot be reached, a saved copy that is past its time
  limit is used and its date is given. Before, it was an error. Error
  messages now say whether there is no such file, the AEC refused, its
  site is offline, or the connection failed. A lost connection is tried
  up to three times.

- A column that the AEC removes or renames is an error that names it,
  not a table without it. One that it adds is left out, so that a table
  has the same columns at every election.

- [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md)
  deletes only files that readaec downloaded. If you had pointed
  `options(readaec.cache_dir = )` at a folder that held your own work,
  it deleted every file in it. The default folder was never affected.

- Installing and checking the package needs no connection. The guide in
  version 0.2.1 downloaded results while the package was being built, so
  it could not be built while the AEC’s results site was offline.

- The package no longer needs dplyr or glue. It now declares rlang,
  which its messages use.

## readaec 0.2.1

CRAN release: 2026-12-02

- Downloads now time out instead of hanging. httr2 sets no transfer
  timeout, so an AEC server that accepted the connection and then
  stalled would hang the R session indefinitely (and on CRAN, the whole
  check). Requests now abort after 20 seconds without a connection, or
  60 seconds of a stalled transfer, and the failure is reported with the
  file name and URL. Slow but progressing downloads still finish.

- The download cache now expires. Cached files were reused forever, so a
  user who first downloaded a file while the AEC was still counting, or
  before the AEC revised it, kept the stale copy until they called
  [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md)
  or passed `refresh = TRUE`. Files older than 30 days are now
  downloaded again; set `options(readaec.cache_ttl = )` in hours to
  change this.

## readaec 0.2.0

CRAN release: 2026-08-02

### New data

- By-election support: `list_by_elections()` plus
  `get_by_election_fp()`, `get_by_election_tcp()`,
  `get_by_election_tpp()`, and `get_by_election_candidates()`. Covers
  all 24 House by-elections with AEC CSV downloads, from Gippsland 2008
  to Farrer 2026.
- Referendum support: `list_referendums()`, `get_referendum_by_booth()`,
  and `get_referendum_turnout()` for the 2023 Voice referendum,
  including booth-level Yes/No counts.
- `get_dop()` returns the full count-by-count distribution of
  preferences by division, the dataset needed to analyse seats won from
  behind on preference flows.
- [`get_tcp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tcp_by_booth.md)
  returns two-candidate preferred votes by polling place.
- `get_senators_elected()` returns senators elected in order of
  election.

### Improvements and fixes

- [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
  now reports the party that actually won each seat (`winner_from`,
  `winner_to`), joined from the AEC members elected file. Previously
  winners were inferred from TPP shares, which misidentified seats won
  by independents and minor parties. The TPP-based columns are retained
  as `tpp_leader_from` and `tpp_leader_to`.
- All data functions gain a `refresh` argument to force a re-download,
  useful on election night when cached counts go stale.
- HTTP failures now produce a readable error with the status code.
  Previously the status check was unreachable because ‘httr2’ errors on
  non-200 responses before the check ran.
- Downloads are written to a temporary file and only moved into the
  cache once complete, so an interrupted download can no longer leave a
  corrupt file that is served from cache indefinitely.
- Requests now identify the package via a user agent and retry up to
  three times on transient failures.
- Column types are now guessed from the whole file rather than the first
  1000 rows, fixing parsing warnings on
  [`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md).

## readaec 0.1.3 (not released)

- Added HTTP status validation to
  [`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md)
  for consistency with other data functions.

## readaec 0.1.2

CRAN release: 2026-03-16

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(readaec.cache_dir = ...)`.
- Replaced `rappdirs` dependency with
  [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html) (base
  R).

## readaec 0.1.1

CRAN release: 2026-03-10

- Added AEC web service URL to DESCRIPTION per CRAN policy
- Added `\value` documentation to
  [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md)
- Changed `\dontrun{}` to `\donttest{}` in all examples that require a
  network connection

## readaec 0.1.0

- First version. CRAN’s first was 0.1.1.
- Functions for accessing House of Representatives data:
  [`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md),
  [`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md),
  [`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md).
- Booth-level functions:
  [`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md),
  [`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md).
- Senate data: `get_senate()`.
- Candidate and enrolment data:
  [`get_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_candidates.md),
  `get_enrolment()`,
  [`get_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_turnout.md),
  [`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md).
- Cross-election swing analysis:
  [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md).
- Local caching via `rappdirs` with
  [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md).
- Data available for federal elections 2007–2025.
