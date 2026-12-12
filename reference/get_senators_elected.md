# Get senators elected

Returns the senators elected at each election, in the order they were
elected within each state or territory.

## Usage

``` r
get_senators_elected(year, refresh = FALSE)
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

A tidy data frame with one row per senator elected, including `state`,
`given_name`, `surname`, `party`, `party_name`, and `elected_order`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_senators_elected(2025)
#> Downloading from AEC: SenateSenatorsElectedDownload-31496.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download SenateSenatorsElectedDownload-31496.csv (HTTP 403).
options(op)
# }
```
