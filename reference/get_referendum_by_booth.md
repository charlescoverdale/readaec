# Get referendum results by polling place

Returns Yes and No votes for every polling place, including formal and
informal counts.

## Usage

``` r
get_referendum_by_booth(year = 2023, state = NULL, refresh = FALSE)
```

## Arguments

- year:

  Referendum year. Use
  [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md)
  to see available years. Defaults to 2023 (the Voice referendum).

- state:

  Filter to a specific state (e.g. "VIC"). NULL returns all states.

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A tidy data frame of Yes/No votes by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
try({
  get_referendum_by_booth(2023, state = "TAS")
})
#> Downloading from AEC:
#> ReferendumPollingPlaceResultsByStateDownload-29581-TAS.csv
#> Error in aec_download(url, paste0(filename, ".csv"), refresh) : 
#>   Failed to download
#> ReferendumPollingPlaceResultsByStateDownload-29581-TAS.csv (HTTP 403).
options(op)
# }
```
