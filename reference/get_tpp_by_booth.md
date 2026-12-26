# Get two-party preferred votes by polling place

Votes for Labor and for the Coalition at every polling place once
preferences are passed on to one or the other.

## Usage

``` r
get_tpp_by_booth(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per polling place:

- state, division_id, division, pollingplaceid, pollingplace:

  Where the votes were cast.

- alp_votes, alp_pct, lnp_votes, lnp_pct, total_votes:

  Votes and shares for Labor and for the Coalition, as in
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md).
  The shares are missing where nobody voted.

- alp_swing:

  Swing to Labor in percentage points since the last election. Missing
  where the AEC has no earlier result for the polling place, such as a
  new one.

- year:

  The election year.

## Which votes are included

The AEC's polling place files hold ordinary votes only: those cast in
person for the voter's own division on the day or, from 2010, at an
early voting centre. Postal, absent, provisional and other declaration
votes are counted for the whole division and belong to no polling place,
so rows here do not add up to the result. In 2025 they held 80% of all
formal votes. Use
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md)
for division totals.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_tpp_by_booth(2022)
})
#> Downloading HouseTppByPollingPlaceDownload-27966.csv from the AEC.
#> Error : Could not download HouseTppByPollingPlaceDownload-27966.csv from the
#> AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTppByPollingPlaceDownload-27966.csv>
options(op)
# }
```
