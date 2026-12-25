# Get first preference votes by polling place

Get first preference votes by polling place

## Usage

``` r
get_fp_by_booth(year, state = NULL, refresh = FALSE)
```

## Arguments

- year:

  Election year. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- state:

  Filter to a specific state (e.g. "VIC"). NULL returns all states.

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.
  Useful on election night when counts are still updating.

## Value

A tidy data frame of first preference votes by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
try({
  get_fp_by_booth(2022, state = "VIC")
})
#> Downloading from AEC: HouseStateFirstPrefsByPollingPlaceDownload-27966-VIC.csv
#> Error in aec_download(url, paste0(filename, ".csv"), refresh) : 
#>   Failed to download
#> HouseStateFirstPrefsByPollingPlaceDownload-27966-VIC.csv (HTTP 403).
options(op)
# }
```
