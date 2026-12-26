# Get turnout by division

How many people voted for the House of Representatives in each division,
including those whose votes were informal.

## Usage

``` r
get_turnout(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per division: `division_id`, `division`, `state`,
`enrolment`, `turnout` (people who voted), `turnoutpercentage`,
`turnoutswing` (change in turnout since the election before, in
percentage points) and `year`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_turnout(2022)
})
#> Downloading HouseTurnoutByDivisionDownload-27966.csv from the AEC.
#> Error : Could not download HouseTurnoutByDivisionDownload-27966.csv from the
#> AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/27966/Website/Downloads/HouseTurnoutByDivisionDownload-27966.csv>
options(op)
# }
```
