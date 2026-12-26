# Get members elected to the House of Representatives

Get members elected to the House of Representatives

## Usage

``` r
get_members_elected(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per seat: `division_id`, `division`, `state`,
`candidateid`, `given_name`, `surname`, `party_name`, `party` and
`year`. These are the members elected on polling day. Later by-elections
are in
[`list_by_elections()`](https://charlescoverdale.github.io/readaec/reference/list_by_elections.md).

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  members <- get_members_elected(2022)
  sort(table(members$party), decreasing = TRUE)
})
#> Downloading HouseMembersElectedDownload-27966.csv from the AEC.
#> Error : Could not download HouseMembersElectedDownload-27966.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseMembersElectedDownload-27966.csv>
options(op)
# }
```
