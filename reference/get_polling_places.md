# Get polling place locations

Returns all polling place addresses and coordinates for a given
election.

## Usage

``` r
get_polling_places(year, division = NULL, refresh = FALSE)
```

## Arguments

- year:

  Election year. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- division:

  Filter to a specific division name. NULL returns all.

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A tidy data frame of polling places with lat/lon coordinates.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_polling_places(2022)
#> Downloading from AEC: GeneralPollingPlacesDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download GeneralPollingPlacesDownload-27966.csv (HTTP 403).
get_polling_places(2022, division = "Kooyong")
#> Downloading from AEC: GeneralPollingPlacesDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download GeneralPollingPlacesDownload-27966.csv (HTTP 403).
options(op)
# }
```
