# Get senators elected

The senators elected at each election, in the order they were elected
within each state or territory.

## Usage

``` r
get_senators_elected(year, refresh = FALSE)
```

## Arguments

- year:

  Election year, from 2004. See
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md).
  2014 gives the Western Australian Senate election.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per senator: `state`, `given_name`, `surname`,
`party_name`, `party`, `elected_order` and `year`. Most elections fill
40 of the 76 seats. The double dissolution of 2016 filled them all.

## Western Australia in 2013 and 2014

The Senate result for Western Australia at the 2013 election was
declared void in February 2014 and voters went back to the polls on 5
April. The AEC's 2013 files still hold the void result. Use
`year = 2014` for the election that replaced it, which has rows for
Western Australia only.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_senators_elected(2025)
})
#> Downloading SenateSenatorsElectedDownload-31496.csv from the AEC.
#> Error : Could not download SenateSenatorsElectedDownload-31496.csv from the AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/31496/Website/Downloads/SenateSenatorsElectedDownload-31496.csv>
options(op)
# }
```
