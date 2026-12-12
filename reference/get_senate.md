# Get Senate first preference votes by state

Get Senate first preference votes by state

## Usage

``` r
get_senate(year, refresh = FALSE)
```

## Arguments

- year:

  Election year. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.
  Useful on election night when counts are still updating.

## Value

A tidy data frame of Senate first preference votes by state.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_senate(2022)
#> Downloading from AEC: SenateFirstPrefsByStateByVoteTypeDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download SenateFirstPrefsByStateByVoteTypeDownload-27966.csv
#> (HTTP 403).
options(op)
# }
```
