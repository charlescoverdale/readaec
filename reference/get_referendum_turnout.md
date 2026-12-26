# Get referendum turnout

How many people were enrolled and how many voted, with every type of
vote included.

## Usage

``` r
get_referendum_turnout(year = 2023, by = "division", refresh = FALSE)
```

## Arguments

- year:

  Referendum year. See
  [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md).

- by:

  `"division"` (the default) or `"state"`.

- refresh:

  If `TRUE`, download the file again even if there is a recent copy on
  this computer. Useful while votes are being counted.

## Value

A tibble with one row per division, or per state and territory:
`enrolment`, `turnout` (people who voted), `turnoutpercentage` and
`year`, after `division_id`, `division` and `state`, or `state` and its
full name, `statenm`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
try({
  get_referendum_turnout(2023, by = "state")
})
#> Downloading ReferendumTurnoutByStateDownload-29581.csv from the AEC.
#> Error : Could not download ReferendumTurnoutByStateDownload-29581.csv from the
#> AEC.
#> ✖ The AEC refused the request (HTTP 403). It turns away some networks,
#>   including GitHub's servers.
#> ℹ Try again later. If the AEC's results site stays offline, see `?readaec`.
#> ℹ Address:
#>   <https://results.aec.gov.au/29581/Website/Downloads/ReferendumTurnoutByStateDownload-29581.csv>
options(op)
# }
```
