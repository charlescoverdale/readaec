# Get referendum turnout

Get referendum turnout

## Usage

``` r
get_referendum_turnout(year = 2023, by = "division", refresh = FALSE)
```

## Arguments

- year:

  Referendum year. Use
  [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md)
  to see available years. Defaults to 2023 (the Voice referendum).

- by:

  Aggregation level: "division" (default) or "state".

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A tidy data frame of enrolment and turnout.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
try({
  get_referendum_turnout(2023)
  get_referendum_turnout(2023, by = "state")
})
#> Downloading from AEC: ReferendumTurnoutByDivisionDownload-29581.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,  : 
#>   Failed to download ReferendumTurnoutByDivisionDownload-29581.csv (HTTP
#> 403).
options(op)
# }
```
