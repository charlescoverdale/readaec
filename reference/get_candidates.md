# Get all candidates for an election

Get all candidates for an election

## Usage

``` r
get_candidates(year, chamber = "house", refresh = FALSE)
```

## Arguments

- year:

  Election year. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- chamber:

  "house" or "senate".

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A tidy data frame of candidates.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_candidates(2022)
#> Downloading from AEC: HouseCandidatesDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseCandidatesDownload-27966.csv (HTTP 403).
get_candidates(2022, chamber = "senate")
#> Downloading from AEC: SenateCandidatesDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download SenateCandidatesDownload-27966.csv (HTTP 403).
options(op)
# }
```
