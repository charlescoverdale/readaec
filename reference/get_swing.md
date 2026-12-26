# Compare two elections, division by division

The change in the two-party preferred vote between any two federal
elections, and whether each seat changed hands.

## Usage

``` r
get_swing(from, to, division = NULL, state = NULL, refresh = FALSE)
```

## Arguments

- from, to:

  The two election years, earlier first. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- division:

  One or more division names to keep, in any case. A renamed division
  can be given by either name.

- state:

  One or more state abbreviations to keep, such as `"VIC"`.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per division, largest swing first:

- division:

  Name at the later election, or at the earlier one if the division has
  gone.

- division_from:

  Name at the earlier election.

- division_id:

  The AEC's number for it, from the same election as `division`.

- state:

  State abbreviation.

- alp_pct_from, alp_pct_to, alp_swing:

  Labor's two-party share at each election and the change, in percentage
  points.

- aec_alp_swing:

  The AEC's swing to Labor, allowing for new boundaries. Missing unless
  the two elections were one after the other.

- lnp_pct_from, lnp_pct_to, lnp_swing:

  The same for the Coalition.

- winner_from, winner_to:

  Party that won the seat, as the AEC wrote it at the time.

- tpp_leader_from, tpp_leader_to:

  Side ahead on the two-party count: `"ALP"`, or `"LNP"` for the
  Coalition. Not always the side that won.

- seat_changed:

  `TRUE` if a different party won. Missing where the division did not
  exist at both elections.

- redistribution_flag:

  `TRUE` if the division's boundaries changed enough to matter: see the
  section on boundary changes. Missing where the AEC's file has no swing
  to compare with.

- year_from, year_to:

  The two years.

## Boundary changes

Boundaries are redrawn between elections, so a division is not always
the same place at both. `alp_swing` and `lnp_swing` are the plain change
in the published shares and take no account of that. For two elections
in a row, `aec_alp_swing` is the swing the AEC publishes, which it
measures from the result it works out for the earlier election on the
new boundaries. Prefer it where `redistribution_flag` is `TRUE`: the
plain change can even have the wrong sign, as in Riverina from 2022 to
2025 (2.23 against the AEC's -2.91).

`redistribution_flag` is `TRUE` where the division did not exist at one
of the two elections, or where the AEC's swing differs from the plain
change by more than 0.1 points at any election along the way. A redrawn
boundary that made no more difference than that is not flagged.

## Renamed divisions

A division that was given a new name is followed from the old name to
the new one, for example Batman to Cooper in 2019. In 2010 the name Reid
passed to the division that had been Lowe, and in 2016 the name Hunter
passed to the one that had been Charlton. The divisions first called
Reid and Hunter were abolished. They have rows of their own that end
there.

## Seats that changed hands

`winner_from` and `winner_to` are the parties that won on the two
polling days, from
[`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md),
so seats won by independents and small parties are right. By-elections
in between are not considered. `seat_changed` compares the two parties.
Queensland's Liberals, Nationals and Liberal National Party count as one
party throughout. Elsewhere a seat that passed from the Liberals to the
Nationals counts as changed. So does a seat whose member changed party
and won again, such as Kennedy in 2013 and Calare in 2025. A seat passed
from one independent to another counts as unchanged. For two elections
in a row the result matches the AEC's own list of seats that changed
hands, apart from Kennedy in 2013, which the AEC leaves out.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  # Every division, 2022 to 2025
  get_swing(2022, 2025)

  # Two states
  get_swing(2022, 2025, state = c("VIC", "NSW"))

  # One seat over a longer period
  get_swing(2013, 2025, division = "Kooyong")
})
#> Downloading HouseTppByDivisionDownload-27966.csv from the AEC.
#> Error : Could not download HouseTppByDivisionDownload-27966.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTppByDivisionDownload-27966.csv>
options(op)
# }
```
