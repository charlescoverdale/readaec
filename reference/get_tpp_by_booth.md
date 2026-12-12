# Get two-party preferred votes by polling place

Get two-party preferred votes by polling place

## Usage

``` r
get_tpp_by_booth(year, refresh = FALSE)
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

A tidy data frame of TPP votes by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_tpp_by_booth(2022)
#> Downloading from AEC: HouseTppByPollingPlaceDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByPollingPlaceDownload-27966.csv (HTTP 403).
options(op)
# }
```
